import 'dart:ui_web' as ui_web;
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../../../core/constants.dart';

/// Embeds a real Mapbox GL JS map inside Flutter web using HtmlElementView.
class MapboxWebView extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double bearing;
  final double pitch;
  final double zoom;
  final String viewId;

  /// When true, the next position update uses jumpTo (instant) instead
  /// of easeTo (smooth pan). Set this for city-level teleportation.
  final bool teleport;

  const MapboxWebView({
    super.key,
    required this.latitude,
    required this.longitude,
    this.bearing = 0,
    this.pitch = AppConstants.defaultPitch,
    this.zoom = AppConstants.defaultZoom,
    this.viewId = 'mapbox-map',
    this.teleport = false,
  });

  @override
  State<MapboxWebView> createState() => _MapboxWebViewState();
}

class _MapboxWebViewState extends State<MapboxWebView> {
  bool _registered = false;

  @override
  void initState() {
    super.initState();
    _registerView();
  }

  void _registerView() {
    if (_registered) return;
    _registered = true;

    ui_web.platformViewRegistry.registerViewFactory(
      widget.viewId,
      (int viewId) {
        final container = web.document.createElement('div') as web.HTMLDivElement;
        container.id = 'mapbox-container-$viewId';
        container.style
          ..width = '100%'
          ..height = '100%'
          ..position = 'relative';

        // Initialize Mapbox after the element is attached to DOM
        Future.delayed(const Duration(milliseconds: 100), () {
          _initMapbox(container.id);
        });

        return container;
      },
    );
  }

  void _initMapbox(String containerId) {
    _jsInitMap(
      containerId.toJS,
      AppConstants.mapboxAccessToken.toJS,
      AppConstants.mapboxStyleUrl.toJS,
      widget.longitude.toJS,
      widget.latitude.toJS,
      widget.zoom.toJS,
      widget.pitch.toJS,
      widget.bearing.toJS,
    );
  }

  @override
  void didUpdateWidget(MapboxWebView oldWidget) {
    super.didUpdateWidget(oldWidget);

    final posChanged = oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude ||
        oldWidget.bearing != widget.bearing;

    final cameraChanged = oldWidget.pitch != widget.pitch ||
        oldWidget.zoom != widget.zoom;

    // Teleport mode: instant jump (for city switches)
    if (widget.teleport && posChanged) {
      _jsJumpTo(
        widget.longitude.toJS,
        widget.latitude.toJS,
        widget.zoom.toJS,
        widget.pitch.toJS,
        widget.bearing.toJS,
      );
      return; // jumpTo sets everything at once, no need for separate camera update
    }

    // Joystick/keyboard movement: jumpTo (instant) to stay in sync with
    // the Flutter POI overlay. easeTo's 100ms animation caused drift.
    if (posChanged) {
      _jsJumpTo(
        widget.longitude.toJS,
        widget.latitude.toJS,
        widget.zoom.toJS,
        widget.pitch.toJS,
        widget.bearing.toJS,
      );
    } else if (cameraChanged) {
      // Camera-only changes (pitch/zoom sliders): smooth is fine, no POI drift
      _jsUpdateCamera(
        widget.pitch.toJS,
        widget.zoom.toJS,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: widget.viewId);
  }
}

// ── JS interop ──

@JS('initNyotaMap')
external void _jsInitMap(
  JSString containerId,
  JSString accessToken,
  JSString style,
  JSNumber lng,
  JSNumber lat,
  JSNumber zoom,
  JSNumber pitch,
  JSNumber bearing,
);

@JS('flyToNyota')
external void _jsFlyTo(
  JSNumber lng,
  JSNumber lat,
  JSNumber bearing,
);

@JS('jumpToNyota')
external void _jsJumpTo(
  JSNumber lng,
  JSNumber lat,
  JSNumber zoom,
  JSNumber pitch,
  JSNumber bearing,
);

@JS('updateNyotaCamera')
external void _jsUpdateCamera(
  JSNumber pitch,
  JSNumber zoom,
);

@JS('setNyotaPois')
external void _jsSetPois(JSString geojsonString);

@JS('clearNyotaPois')
external void _jsClearPois();

@JS('updateNyotaPois')
external void _jsUpdatePois(JSString geojsonString);

/// Public helper — call from map_screen to push POI data to the Mapbox map.
void mapboxSetPois(String geojsonString) => _jsSetPois(geojsonString.toJS);
void mapboxClearPois() => _jsClearPois();
void mapboxUpdatePois(String geojsonString) => _jsUpdatePois(geojsonString.toJS);

/// ── Attempt 6: Direct JS interop via extension types ──
/// Access the global `nyotaMap` object directly and call `.project()`
/// using dart:js_interop extension types. This avoids the global function
/// lookup that crashed in Attempt 5 (stale index.html issue).

/// Top-level getter for the global `nyotaMap` JS variable.
/// Returns null if the map hasn't been initialized yet.
@JS('nyotaMap')
external JSObject? get _nyotaMapGlobal;

/// Wrapper for the Mapbox `Point` returned by `map.project()`.
extension type _MapboxPoint._(JSObject _) implements JSObject {
  external double get x;
  external double get y;
}

/// Wrapper for the Mapbox map instance stored as `window.nyotaMap`.
extension type _MapboxMapRef._(JSObject _) implements JSObject {
  external _MapboxPoint project(JSArray lngLat);
}

/// Projects a geographic coordinate to screen pixel position using
/// Mapbox's internal projection engine. Returns (x, y) or null if map
/// not ready. This accounts for Mercator, pitch, bearing, and zoom —
/// pixel-perfect alignment with map tiles.
({double x, double y})? mapboxProject(double lng, double lat) {
  try {
    final mapObj = _nyotaMapGlobal;
    if (mapObj == null) return null;

    final map = _MapboxMapRef._(mapObj);
    final coords = <JSAny>[lng.toJS, lat.toJS].toJS;
    final point = map.project(coords);
    return (x: point.x, y: point.y);
  } catch (e) {
    // Map not ready or interop issue — caller should fall back to manual math
    return null;
  }
}
