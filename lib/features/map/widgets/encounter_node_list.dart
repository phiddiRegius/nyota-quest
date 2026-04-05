import 'dart:math';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/constants.dart';
import '../../../shared/models/quest_location.dart';

/// Callback type for projecting geographic coords to screen pixels.
/// Returns (x, y) screen position or null if projection unavailable.
typedef MapProjection = ({double x, double y})? Function(double lng, double lat);

/// Renders nearby quest locations as encounter nodes on the map canvas.
/// When [projectPoint] is provided (from Mapbox's map.project()), POIs
/// stay pixel-perfect with map tiles. Falls back to manual Mercator math.
class EncounterNodeList extends StatelessWidget {
  final List<QuestLocation> locations;
  final double userLat;
  final double userLng;
  final String? nearestId;
  final double nearestDistance;
  final double zoom;
  final double pitch;
  final double interactionRadius;

  /// Optional Mapbox projection function — eliminates drift when available.
  final MapProjection? projectPoint;

  const EncounterNodeList({
    super.key,
    required this.locations,
    required this.userLat,
    required this.userLng,
    this.nearestId,
    required this.nearestDistance,
    this.zoom = AppConstants.defaultZoom,
    this.pitch = AppConstants.defaultPitch,
    this.interactionRadius = 40.0,
    this.projectPoint,
  });

  /// Pixels per degree of longitude at a given zoom level.
  /// Mapbox uses 256 * 2^zoom pixels for 360 degrees at the equator,
  /// adjusted by cos(latitude) for the local meridian.
  double _pixelsPerDegreeLng(double zoom, double lat) {
    return 256 * pow(2, zoom) / 360 * cos(lat * pi / 180);
  }

  double _pixelsPerDegreeLat(double zoom) {
    return 256 * pow(2, zoom) / 360;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final pxPerDegLng = _pixelsPerDegreeLng(zoom, userLat);
    final pxPerDegLat = _pixelsPerDegreeLat(zoom);

    // Pitch compression factor (fallback math only)
    final pitchFactor = cos(pitch * pi / 180);

    return Stack(
      children: locations.map((loc) {
        double screenX;
        double screenY;

        // Try Mapbox's own projection first (pixel-perfect, no drift)
        final projected = projectPoint?.call(loc.longitude, loc.latitude);
        if (projected != null) {
          screenX = projected.x;
          screenY = projected.y;
        } else {
          // Fallback: manual Mercator approximation (drifts at pitch)
          final dLng = loc.longitude - userLng;
          final dLat = loc.latitude - userLat;
          screenX = size.width / 2 + dLng * pxPerDegLng;
          screenY = size.height / 2 - dLat * pxPerDegLat * pitchFactor;
        }

        // Off-screen check
        if (screenX < -50 || screenX > size.width + 50 ||
            screenY < -50 || screenY > size.height + 50) {
          return const SizedBox.shrink();
        }

        final isNearest = loc.id == nearestId;
        final distance = _haversineMeters(
            userLat, userLng, loc.latitude, loc.longitude);

        final proximityLevel = distance < AppConstants.proximityImmediate
            ? _ProximityLevel.immediate
            : distance < AppConstants.proximityClose
                ? _ProximityLevel.close
                : distance < AppConstants.proximityVisible
                    ? _ProximityLevel.visible
                    : _ProximityLevel.distant;

        final inRange = distance <= interactionRadius;

        return Positioned(
          left: screenX - 20,
          top: screenY - 20,
          child: _EncounterNode(
            location: loc,
            proximityLevel: proximityLevel,
            isNearest: isNearest,
            inInteractionRange: inRange,
          ),
        );
      }).toList(),
    );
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
}

enum _ProximityLevel { immediate, close, visible, distant }

class _EncounterNode extends StatefulWidget {
  final QuestLocation location;
  final _ProximityLevel proximityLevel;
  final bool isNearest;
  final bool inInteractionRange;

  const _EncounterNode({
    required this.location,
    required this.proximityLevel,
    required this.isNearest,
    this.inInteractionRange = false,
  });

  @override
  State<_EncounterNode> createState() => _EncounterNodeState();
}

class _EncounterNodeState extends State<_EncounterNode>
    with TickerProviderStateMixin {
  late AnimationController _breatheController;
  late AnimationController _flashController;

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void didUpdateWidget(_EncounterNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Start or stop the flash based on interaction range
    if (widget.inInteractionRange && !oldWidget.inInteractionRange) {
      _flashController.repeat(reverse: true);
    } else if (!widget.inInteractionRange && oldWidget.inInteractionRange) {
      _flashController.stop();
      _flashController.reset();
    }
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  Color get _nodeColor {
    final cats = widget.location.categories;
    if (cats != null && cats.isNotEmpty) {
      return NyotaTheme.categoryColor(cats.first);
    }
    return NyotaTheme.stardustGold;
  }

  double get _scale {
    switch (widget.proximityLevel) {
      case _ProximityLevel.immediate:
        return 1.2;
      case _ProximityLevel.close:
        return 1.05;
      case _ProximityLevel.visible:
        return 0.9;
      case _ProximityLevel.distant:
        return 0.75;
    }
  }

  double get _opacity {
    switch (widget.proximityLevel) {
      case _ProximityLevel.immediate:
        return 1.0;
      case _ProximityLevel.close:
        return 0.85;
      case _ProximityLevel.visible:
        return 0.6;
      case _ProximityLevel.distant:
        return 0.3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shouldBreathe = widget.proximityLevel == _ProximityLevel.immediate ||
        widget.proximityLevel == _ProximityLevel.close;
    final inRange = widget.inInteractionRange;

    return AnimatedBuilder(
      animation: Listenable.merge([_breatheController, _flashController]),
      builder: (context, child) {
        final breatheScale = shouldBreathe
            ? 1.0 + _breatheController.value * 0.08
            : 1.0;

        // Flash: rapid opacity pulse + scale bump when in interaction range
        final flashValue = _flashController.value;
        final flashOpacity = inRange ? 0.6 + flashValue * 0.4 : 0.0;
        final flashScale = inRange ? 1.0 + flashValue * 0.15 : 1.0;

        return Transform.scale(
          scale: _scale * breatheScale * flashScale,
          child: Opacity(
            opacity: inRange ? 1.0 : _opacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Outer interaction ring (only when in range)
                if (inRange)
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _nodeColor.withOpacity(flashOpacity * 0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _nodeColor.withOpacity(flashOpacity * 0.3),
                          blurRadius: 16 + flashValue * 8,
                          spreadRadius: flashValue * 4,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: _buildNodeCircle(),
                  )
                else
                  _buildNodeCircle(),

                // Label (only when close enough)
                if (widget.proximityLevel != _ProximityLevel.distant) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: inRange
                          ? _nodeColor.withOpacity(0.15)
                          : Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(6),
                      border: inRange
                          ? Border.all(
                              color: _nodeColor.withOpacity(0.3), width: 1)
                          : null,
                    ),
                    child: Text(
                      widget.location.name,
                      style: TextStyle(
                        fontSize: 9,
                        color: inRange
                            ? _nodeColor
                            : Colors.white.withOpacity(0.8),
                        fontWeight:
                            inRange ? FontWeight.w700 : FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNodeCircle() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _nodeColor.withOpacity(
            widget.inInteractionRange ? 0.35 : 0.2),
        border: Border.all(
          color: _nodeColor.withOpacity(
              widget.inInteractionRange ? 0.9 : 0.6),
          width: widget.isNearest ? 2.5 : 1.5,
        ),
        boxShadow: widget.proximityLevel == _ProximityLevel.immediate
            ? [
                BoxShadow(
                  color: _nodeColor.withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Icon(
        _categoryIcon(widget.location.categories?.firstOrNull),
        size: 16,
        color: _nodeColor,
      ),
    );
  }

  IconData _categoryIcon(String? category) {
    switch (category) {
      case 'culture':
        return Icons.account_balance;
      case 'nature':
        return Icons.park;
      case 'food':
        return Icons.restaurant;
      case 'scenic':
        return Icons.landscape;
      case 'nightlife':
        return Icons.nightlife;
      case 'transport':
        return Icons.directions_transit;
      case 'landmark':
        return Icons.location_city;
      case 'waterfront':
        return Icons.water;
      case 'temple':
        return Icons.temple_buddhist;
      case 'garden':
        return Icons.local_florist;
      case 'museum':
        return Icons.museum;
      case 'university':
        return Icons.school;
      case 'shopping':
        return Icons.shopping_bag;
      case 'park':
        return Icons.park;
      case 'arts':
        return Icons.palette;
      default:
        return Icons.place;
    }
  }
}
