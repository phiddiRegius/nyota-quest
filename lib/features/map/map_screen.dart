import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../shared/providers/location_provider.dart';
import '../../shared/providers/quest_provider.dart';
import '../../shared/models/quest_location.dart';
import '../../shared/models/quest.dart';
import 'widgets/search_bar_overlay.dart';
import 'widgets/contextual_chips.dart';
import 'widgets/movement_joystick.dart';
import 'widgets/encounter_overlay.dart';
import 'widgets/proximity_banner.dart';
import 'widgets/user_marker.dart';
import 'widgets/mapbox_web.dart';
import 'widgets/dev_sidebar.dart';
import 'widgets/encounter_node_list.dart';
import 'widgets/zone_intro_overlay.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  // Simulated position for dev mode joystick movement
  double _simLat = AppConstants.defaultLat;
  double _simLng = AppConstants.defaultLng;

  // DEV camera controls
  double _pitch = AppConstants.defaultPitch;
  double _bearing = 0;
  double _zoom = AppConstants.defaultZoom;
  bool _bearingLocked = true;

  // DEV movement
  double _moveSpeed = 15; // meters per second

  // DEV toggles
  bool _joystickVisible = true;
  bool _keyboardEnabled = true;
  bool _devSidebarOpen = false;
  String _currentCity = 'shanghai';

  // Zone intro state
  bool _showZoneIntro = true; // starts true — plays on first load
  String _introCity = 'shanghai'; // which city the intro is for

  // Teleport flag — true during city switches so map uses jumpTo
  bool _teleport = false;

  // Keyboard movement state
  final Set<LogicalKeyboardKey> _pressedKeys = {};
  Timer? _keyboardMoveTimer;
  final FocusNode _focusNode = FocusNode();

  // DEV generated POIs — created once, stay at fixed positions
  List<QuestLocation> _devPois = [];

  // Encounter state
  QuestLocation? _nearestLocation;
  double _nearestDistance = double.infinity;
  Quest? _activeEncounter;
  bool _showEncounterOverlay = false;

  /// Interaction radius in meters (~40m, same as Pokemon Go pokestop range)
  static const double interactionRadius = 40.0;

  @override
  void initState() {
    super.initState();
    // Auto-focus for keyboard input
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _keyboardMoveTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Movement ──

  double get _speedFactor {
    // Convert m/s to approximate lat/lng delta per tick (50ms ticks)
    // ~111,000m per degree of latitude
    return (_moveSpeed / 111000) * 0.05;
  }

  void _onJoystickMove(double dx, double dy) {
    setState(() {
      _simLat += dy * _speedFactor;
      _simLng += dx * _speedFactor;
    });
    _checkProximity();
  }

  // ── Keyboard handling ──

  void _onKeyEvent(KeyEvent event) {
    if (!_keyboardEnabled || !AppConstants.devMode) return;

    // Don't capture keys when sidebar is open and a slider might need them
    if (_devSidebarOpen) return;

    if (event is KeyDownEvent) {
      _pressedKeys.add(event.logicalKey);
      _startKeyboardMovement();
    } else if (event is KeyUpEvent) {
      _pressedKeys.remove(event.logicalKey);
      if (_pressedKeys.isEmpty) {
        _stopKeyboardMovement();
      }
    }
  }

  void _startKeyboardMovement() {
    _keyboardMoveTimer?.cancel();
    _applyKeyboardMove(); // immediate first tick
    _keyboardMoveTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => _applyKeyboardMove(),
    );
  }

  void _stopKeyboardMovement() {
    _keyboardMoveTimer?.cancel();
    _keyboardMoveTimer = null;
  }

  void _applyKeyboardMove() {
    double dx = 0;
    double dy = 0;

    // WASD
    if (_pressedKeys.contains(LogicalKeyboardKey.keyW) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowUp)) {
      dy += 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.keyS) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowDown)) {
      dy -= 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.keyA) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowLeft)) {
      dx -= 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.keyD) ||
        _pressedKeys.contains(LogicalKeyboardKey.arrowRight)) {
      dx += 1;
    }

    if (dx == 0 && dy == 0) return;

    // Normalize diagonal movement
    if (dx != 0 && dy != 0) {
      final mag = sqrt(dx * dx + dy * dy);
      dx /= mag;
      dy /= mag;
    }

    setState(() {
      _simLat += dy * _speedFactor;
      _simLng += dx * _speedFactor;
    });
    _checkProximity();
  }

  // ── DEV POI generation ──

  void _generateDevPois() {
    setState(() {
      _devPois = _buildTestPois(_simLat, _simLng);
    });
    debugPrint('[NYOTA] Generated ${_devPois.length} POIs at $_simLat, $_simLng');
  }

  void _clearDevPois() {
    setState(() {
      _devPois = [];
      _nearestLocation = null;
      _nearestDistance = double.infinity;
    });
  }

  // ── Proximity ──

  void _checkProximity() {
    final locs = AppConstants.devMode ? _devPois : <QuestLocation>[];

    if (!AppConstants.devMode) {
      // In production, use the provider
      final locations = ref.read(
        nearbyLocationsProvider((lat: _simLat, lng: _simLng)),
      );
      locations.whenData((providerLocs) {
        _updateNearest(providerLocs);
      });
      return;
    }

    _updateNearest(locs);
  }

  void _updateNearest(List<QuestLocation> locs) {
    if (locs.isEmpty) {
      setState(() {
        _nearestLocation = null;
        _nearestDistance = double.infinity;
      });
      return;
    }

    double minDist = double.infinity;
    QuestLocation? nearest;

    for (final loc in locs) {
      final dist = _haversineMeters(
        _simLat, _simLng, loc.latitude, loc.longitude,
      );
      if (dist < minDist) {
        minDist = dist;
        nearest = loc;
      }
    }

    setState(() {
      _nearestLocation = nearest;
      _nearestDistance = minDist;
    });

    // Flutter overlay will re-render via setState above
  }

  double _haversineMeters(double lat1, double lng1, double lat2, double lng2) {
    const R = 6371000.0;
    final dLat = (lat2 - lat1) * pi / 180;
    final dLng = (lng2 - lng1) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
        sin(dLng / 2) * sin(dLng / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  // ── Encounters ──

  void _triggerEncounter(Quest quest) {
    setState(() {
      _activeEncounter = quest;
      _showEncounterOverlay = true;
    });
  }

  void _dismissEncounter() {
    setState(() {
      _showEncounterOverlay = false;
      _activeEncounter = null;
    });
  }

  // ── DEV controls callbacks ──

  void _onCityChanged(String city) {
    setState(() {
      _currentCity = city;
      _introCity = city;
      _showZoneIntro = true;
      _teleport = true; // instant jump, not smooth pan
      if (city == 'shanghai') {
        _simLat = AppConstants.defaultLat;
        _simLng = AppConstants.defaultLng;
      } else if (city == 'chongqing') {
        _simLat = AppConstants.chongqingLat;
        _simLng = AppConstants.chongqingLng;
      } else if (city == 'live') {
        // Request real GPS regardless of dev mode
        _requestLiveLocation();
      }
    });
    // Clear teleport flag after this frame so joystick movement
    // goes back to smooth panning
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _teleport = false);
    });
  }

  Future<void> _requestLiveLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        // Fall back to Shanghai if permission denied
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (mounted) {
        setState(() {
          _simLat = pos.latitude;
          _simLng = pos.longitude;
          _teleport = true;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _teleport = false);
        });
      }
    } catch (e) {
      // GPS unavailable — stay where we are
      debugPrint('Live location error: $e');
    }
  }

  void _onResetView() {
    setState(() {
      _pitch = AppConstants.defaultPitch;
      _bearing = 0;
      _zoom = AppConstants.defaultZoom;
      _bearingLocked = true;
      _moveSpeed = 15;
      if (_currentCity == 'shanghai') {
        _simLat = AppConstants.defaultLat;
        _simLng = AppConstants.defaultLng;
      } else {
        _simLat = AppConstants.chongqingLat;
        _simLng = AppConstants.chongqingLng;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final positionAsync = ref.watch(currentPositionProvider);

    return Scaffold(
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _onKeyEvent,
        child: positionAsync.when(
          loading: () => Container(
            color: NyotaTheme.surfaceDark,
            child: const Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Center(child: Text('Location error: $e')),
          data: (position) {
            // Use simulated position in dev mode
            final lat = AppConstants.devMode ? _simLat : position.latitude;
            final lng = AppConstants.devMode ? _simLng : position.longitude;

            return Stack(
              children: [
                // ── Map layer ──
                _MapCanvas(
                  latitude: lat,
                  longitude: lng,
                  bearing: _bearing,
                  pitch: _pitch,
                  zoom: _zoom,
                  teleport: _teleport,
                  fixedLocations: _devPois,
                  nearestLocation: _nearestLocation,
                  nearestDistance: _nearestDistance,
                  interactionRadius: interactionRadius,
                ),

                // ── Top gradient fade ──
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            NyotaTheme.surfaceDark.withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Search bar ──
                const Positioned(
                  top: 0, left: 0, right: 0,
                  child: SafeArea(
                    child: SearchBarOverlay(),
                  ),
                ),

                // ── Contextual chips ──
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 56),
                      child: ContextualChips(
                        nearestLocation: _nearestLocation,
                        nearestDistance: _nearestDistance,
                      ),
                    ),
                  ),
                ),

                // ── Proximity banner ──
                if (_nearestLocation != null && _nearestDistance < AppConstants.proximityVisible)
                  Positioned(
                    bottom: 180,
                    left: 16, right: 80,
                    child: ProximityBanner(
                      location: _nearestLocation!,
                      distanceMeters: _nearestDistance,
                      onTap: () {
                        final quests = ref.read(
                          questsByLocationProvider(_nearestLocation!.id),
                        );
                        quests.whenData((questList) {
                          if (questList.isNotEmpty) {
                            _triggerEncounter(questList.first);
                          }
                        });
                      },
                    ),
                  ),

                // ── Joystick ──
                if (_joystickVisible && AppConstants.devMode)
                  Positioned(
                    bottom: 40,
                    right: 16,
                    child: MovementJoystick(onMove: _onJoystickMove),
                  ),

                // ── Bottom gradient fade ──
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            NyotaTheme.surfaceDark.withOpacity(0.9),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ── DEV button (sits directly below settings cog) ──
                if (AppConstants.devMode)
                  Positioned(
                    top: 0, right: 0,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 60, right: 16),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _devSidebarOpen = !_devSidebarOpen;
                            });
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _devSidebarOpen
                                  ? Colors.redAccent.withOpacity(0.25)
                                  : NyotaTheme.glassDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _devSidebarOpen
                                    ? Colors.redAccent.withOpacity(0.4)
                                    : Colors.white.withOpacity(0.08),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _devSidebarOpen
                                      ? Icons.chevron_right
                                      : Icons.tune,
                                  color: _devSidebarOpen
                                      ? Colors.redAccent
                                      : Colors.white.withOpacity(0.5),
                                  size: 18,
                                ),
                                Text(
                                  'DEV',
                                  style: TextStyle(
                                    fontSize: 7,
                                    fontWeight: FontWeight.bold,
                                    color: _devSidebarOpen
                                        ? Colors.redAccent
                                        : Colors.white.withOpacity(0.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // ── Keyboard indicator ──
                if (AppConstants.devMode && _keyboardEnabled && !_devSidebarOpen)
                  Positioned(
                    bottom: 40,
                    left: 16,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.keyboard,
                                size: 12, color: Colors.white24),
                            const SizedBox(width: 4),
                            Text(
                              'WASD',
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.white24,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // ── DEV Sidebar ──
                if (AppConstants.devMode)
                  DevSidebar(
                    isOpen: _devSidebarOpen,
                    onClose: () => setState(() => _devSidebarOpen = false),
                    pitch: _pitch,
                    onPitchChanged: (v) => setState(() => _pitch = v),
                    bearing: _bearing,
                    onBearingChanged: (v) => setState(() => _bearing = v),
                    bearingLocked: _bearingLocked,
                    onBearingLockedChanged: (v) =>
                        setState(() => _bearingLocked = v),
                    zoom: _zoom,
                    onZoomChanged: (v) => setState(() => _zoom = v),
                    moveSpeed: _moveSpeed,
                    onMoveSpeedChanged: (v) =>
                        setState(() => _moveSpeed = v),
                    joystickVisible: _joystickVisible,
                    onJoystickVisibleChanged: (v) =>
                        setState(() => _joystickVisible = v),
                    keyboardEnabled: _keyboardEnabled,
                    onKeyboardEnabledChanged: (v) =>
                        setState(() => _keyboardEnabled = v),
                    currentCity: _currentCity,
                    onCityChanged: _onCityChanged,
                    hasPois: _devPois.isNotEmpty,
                    poiCount: _devPois.length,
                    onGeneratePois: _generateDevPois,
                    onClearPois: _clearDevPois,
                    onResetView: _onResetView,
                    lat: lat,
                    lng: lng,
                  ),

                // ── Zone intro (fog of war) ──
                if (_showZoneIntro)
                  ZoneIntroOverlay(
                    key: ValueKey('zone-intro-$_introCity'),
                    cityKey: _introCity,
                    onComplete: () {
                      setState(() => _showZoneIntro = false);
                    },
                  ),

                // ── Encounter overlay ──
                if (_showEncounterOverlay && _activeEncounter != null)
                  EncounterOverlay(
                    quest: _activeEncounter!,
                    location: _nearestLocation,
                    onDismiss: _dismissEncounter,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The map canvas — Mapbox on web, grid fallback on other platforms.
/// POIs are rendered natively on the Mapbox map via GeoJSON layers,
/// not as Flutter widget overlays.
class _MapCanvas extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double bearing;
  final double pitch;
  final double zoom;
  final bool teleport;
  final List<QuestLocation> fixedLocations;
  final QuestLocation? nearestLocation;
  final double nearestDistance;
  final double interactionRadius;

  const _MapCanvas({
    required this.latitude,
    required this.longitude,
    required this.bearing,
    required this.pitch,
    required this.zoom,
    this.teleport = false,
    this.fixedLocations = const [],
    this.nearestLocation,
    this.nearestDistance = double.infinity,
    this.interactionRadius = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF1C1335),
      child: Stack(
        children: [
          // ── Real Mapbox on web, grid fallback on other platforms ──
          if (kIsWeb)
            MapboxWebView(
              latitude: latitude,
              longitude: longitude,
              bearing: bearing,
              pitch: pitch,
              zoom: zoom,
              teleport: teleport,
            )
          else
            CustomPaint(
              size: Size.infinite,
              painter: _MapGridPainter(
                latitude: latitude,
                longitude: longitude,
                bearing: bearing,
              ),
            ),

          // ── POI encounter nodes (Flutter overlay) ──
          if (fixedLocations.isNotEmpty)
            EncounterNodeList(
              locations: fixedLocations,
              userLat: latitude,
              userLng: longitude,
              nearestId: nearestLocation?.id,
              nearestDistance: nearestDistance,
              zoom: zoom,
              pitch: pitch,
              interactionRadius: interactionRadius,
            ),

          // User location marker (center of screen)
          const Center(child: UserMarker()),

          // Coordinates readout
          Positioned(
            bottom: 8, left: 8,
            child: Text(
              '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}',
              style: TextStyle(
                color: Colors.white24,
                fontFamily: 'monospace',
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a subtle grid that shifts with position to give movement feedback.
class _MapGridPainter extends CustomPainter {
  final double latitude;
  final double longitude;
  final double bearing;

  _MapGridPainter({
    required this.latitude,
    required this.longitude,
    required this.bearing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;

    const gridSize = 60.0;

    // Offset based on position to create movement illusion
    final offsetX = (longitude * 100000) % gridSize;
    final offsetY = (latitude * 100000) % gridSize;

    // Vertical lines
    for (double x = -gridSize + offsetX; x < size.width + gridSize; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = -gridSize + offsetY; y < size.height + gridSize; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Road-like lines (slightly brighter, at angles)
    final roadPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 2;

    // Simulated road network based on position
    final roadOffset = (longitude * 50000) % 200;
    for (double i = -200; i < size.width + 200; i += 200) {
      canvas.drawLine(
        Offset(i + roadOffset, 0),
        Offset(i + roadOffset + 100, size.height),
        roadPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) {
    return oldDelegate.latitude != latitude ||
        oldDelegate.longitude != longitude ||
        oldDelegate.bearing != bearing;
  }
}

// ── Dev POI generator ──
// Generates fixed test POIs around a given center point.

const _poiTemplates = [
  {'name': 'Ancient Teahouse',  'name_zh': '古茶馆',   'desc': 'A quiet teahouse where time moves slowly.',           'cats': ['culture', 'food'],     'score': 0.92},
  {'name': 'Night Market',      'name_zh': '夜市',     'desc': 'Street food and neon under the stars.',               'cats': ['food', 'nightlife'],   'score': 0.88},
  {'name': 'Hidden Garden',     'name_zh': '秘密花园',  'desc': 'A pocket of green tucked between towers.',            'cats': ['nature', 'scenic'],    'score': 0.85},
  {'name': 'Rooftop Vista',     'name_zh': '天台观景',  'desc': 'The city unfolds beneath your feet.',                 'cats': ['scenic'],              'score': 0.90},
  {'name': 'Street Art Alley',  'name_zh': '涂鸦巷',   'desc': 'Every wall tells a different story.',                 'cats': ['culture'],             'score': 0.80},
  {'name': 'Old Bridge',        'name_zh': '古桥',     'desc': 'Centuries of footsteps worn into stone.',              'cats': ['culture', 'scenic'],   'score': 0.87},
  {'name': 'Vinyl Bar',         'name_zh': '黑胶酒吧',  'desc': 'Jazz and whiskey in a basement you almost missed.',   'cats': ['nightlife', 'food'],   'score': 0.83},
  {'name': 'Bamboo Trail',      'name_zh': '竹林小道',  'desc': 'Wind through the bamboo and lose the noise.',         'cats': ['nature'],              'score': 0.86},
];

List<QuestLocation> _buildTestPois(double centerLat, double centerLng) {
  final rng = Random(42);
  final results = <QuestLocation>[];

  for (int i = 0; i < _poiTemplates.length; i++) {
    final t = _poiTemplates[i];
    // Scatter 30-120m from center in random directions
    final angle = rng.nextDouble() * 2 * pi;
    final dist = 0.0003 + rng.nextDouble() * 0.0008; // ~30-120m
    final lat = centerLat + dist * sin(angle);
    final lng = centerLng + dist * cos(angle);

    results.add(QuestLocation.fromJson({
      'id': 'dev-loc-${i.toString().padLeft(3, '0')}',
      'name': t['name'],
      'name_zh': t['name_zh'],
      'description': t['desc'],
      'latitude': lat,
      'longitude': lng,
      'radius_meters': 80,
      'categories': t['cats'],
      'signal_score': t['score'],
      'source': 'dev-generated',
      'created_at': '2026-04-05T00:00:00Z',
    }));
  }
  return results;
}

// Category → hex color (must match the JS poiColors map in index.html)
const _categoryHex = {
  'culture': '#E5A54B',
  'nature': '#4BC58A',
  'food': '#E5744B',
  'scenic': '#4BA8E5',
  'nightlife': '#AB4BE5',
  'transport': '#4BD4E5',
};

// Category → emoji icon for Mapbox symbol layer
const _categoryEmoji = {
  'culture': '🏛',
  'nature': '🌿',
  'food': '🍜',
  'scenic': '🏔',
  'nightlife': '🌙',
  'transport': '🚇',
};

/// Build a GeoJSON FeatureCollection string from the fixed POIs,
/// with `inRange` set based on distance to user's current position.
String _buildPoiGeojson(
    List<QuestLocation> pois, double userLat, double userLng) {
  const interactionRange = 40.0; // meters

  final features = pois.map((loc) {
    final dist = _haversineMetersStatic(
        userLat, userLng, loc.latitude, loc.longitude);
    final inRange = dist <= interactionRange;
    final cat = (loc.categories != null && loc.categories!.isNotEmpty)
        ? loc.categories!.first
        : 'culture';

    return {
      'type': 'Feature',
      'geometry': {
        'type': 'Point',
        'coordinates': [loc.longitude, loc.latitude],
      },
      'properties': {
        'id': loc.id,
        'name': loc.name,
        'nameZh': loc.nameZh ?? '',
        'category': cat,
        'color': _categoryHex[cat] ?? '#E5A54B',
        'icon': _categoryEmoji[cat] ?? '📍',
        'inRange': inRange,
        'distance': dist.round(),
      },
    };
  }).toList();

  return jsonEncode({
    'type': 'FeatureCollection',
    'features': features,
  });
}

// Static version of haversine (no `this` reference needed)
double _haversineMetersStatic(
    double lat1, double lng1, double lat2, double lng2) {
  const R = 6371000.0;
  final dLat = (lat2 - lat1) * pi / 180;
  final dLng = (lng2 - lng1) * pi / 180;
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
      sin(dLng / 2) * sin(dLng / 2);
  return R * 2 * atan2(sqrt(a), sqrt(1 - a));
}
