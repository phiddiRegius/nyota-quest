# NYOTA Quest — POI Rendering Fix Log

## The Problem

POIs (Points of Interest) rendered as Flutter widget overlays drift relative to the underlying Mapbox map tiles when the player moves. The POIs are visible and interactive, but they slide out of alignment with the map features (buildings, roads) they should be anchored to.

## Environment

- Flutter 3.41.6, web only (Chrome)
- Mapbox GL JS v3.3.0 embedded via `dart:js_interop` + `HtmlElementView`
- Custom Mapbox style: `mapbox://styles/phiddipus/cm70lhuov001q01rf36e6108b`
- Map settings: minZoom 15, maxZoom 19, pitch 35°, interactive: false

## Architecture Constraint

The Mapbox map runs inside Flutter's `HtmlElementView` (a platform view). Flutter renders its own widgets in a **separate compositing layer on top** of the platform view. This means:

- Mapbox's WebGL canvas renders tiles, buildings, labels (visible ✓)
- Anything Mapbox adds as DOM elements (Markers) or WebGL layers (GeoJSON) is inside the platform view container
- Flutter widgets (UserMarker, gradients, POI overlays) render ABOVE the platform view
- **DOM elements and GeoJSON layers added to Mapbox are NOT visible** because Flutter's overlay covers them

This is the fundamental constraint that has blocked multiple approaches.

---

## Attempt 1: Flutter Widget Overlay with Manual Projection

**Status: WORKS (POIs visible) but DRIFTS**

**Approach:** `EncounterNodeList` widget renders `Positioned` children in a `Stack` overlaid on the map. Screen positions calculated using:

```dart
pxPerDegLng = 256 * 2^zoom / 360 * cos(lat * pi / 180)
pxPerDegLat = 256 * 2^zoom / 360
screenX = size.width / 2 + dLng * pxPerDegLng
screenY = size.height / 2 - dLat * pxPerDegLat * cos(pitch * pi / 180)
```

**Result:** POIs appear on screen with correct styling, labels, proximity detection, and interaction flash. However, they drift relative to map tiles when the player moves — the player moves faster than the POIs.

**Why it drifts:**
1. The linear projection approximation doesn't perfectly match Mapbox's Mercator + 3D perspective at 35° pitch
2. The map uses `easeTo` (100ms animation) for joystick movement, creating a timing desync — the map tiles are mid-animation when Flutter recalculates overlay positions on the next 50ms tick

---

## Attempt 2: Switch Movement from easeTo to jumpTo

**Status: PARTIALLY FIXES drift timing, but projection mismatch remains**

**Approach:** Changed `mapbox_web.dart` so joystick/keyboard movement calls `jumpTo` (instant) instead of `easeTo` (100ms animation). This eliminates the animation timing desync.

**Result:** Reduced drift but did not eliminate it. The underlying projection math mismatch between Flutter's linear calculation and Mapbox's Mercator + perspective projection still causes POIs to slide relative to map features.

---

## Attempt 3: Native Mapbox GeoJSON Layers

**Status: FAILED — layers invisible**

**Approach:** Replaced Flutter overlay with native Mapbox GeoJSON layers:
- Added `nyota-pois` GeoJSON source
- Added 5 layers: `nyota-poi-glow` (circle), `nyota-poi-pulse` (circle), `nyota-poi-circle` (circle), `nyota-poi-icon` (symbol), `nyota-poi-label` (symbol)
- Data-driven styling using feature properties (`color`, `inRange`, `icon`, `name`)
- JS functions: `setNyotaPois()`, `clearNyotaPois()`, `updateNyotaPois()`, `startPoiPulse()`, `stopPoiPulse()`

**Result:** Console logs confirmed:
- GeoJSON parsed successfully (8 features)
- Source added successfully
- All 5 layers added successfully
- No JS errors

But POIs were completely invisible on the map.

**Debugging attempted:**
- Added `console.log` at every step — all passed
- Increased circle-radius to 14-18px with full opacity and white stroke
- Set `text-allow-overlap: true` and `text-ignore-placement: true` on symbol layers
- Used `moveLayer(id)` to force all 5 layers to the top of the Mapbox layer stack
- Logged all style layers to verify layer count

**Suspected cause:** The custom Mapbox style (based on Mapbox Standard) uses a slot/import system that may bury custom layers. OR Flutter's `HtmlElementView` compositing covers the WebGL canvas area where the layers render (though native Mapbox labels like "Marriage Market" DO render, which contradicts this theory).

**Unresolved:** Why do Mapbox's own style labels render but custom GeoJSON circle/symbol layers don't? This remains an open question. Could be style-specific (Standard style slots) or a rendering order issue unique to the custom style.

---

## Attempt 4: Native mapboxgl.Marker DOM Elements

**Status: FAILED — markers invisible**

**Approach:** Matched the Lovable prototype (`china-travel-compass`) exactly:
- Create DOM elements for each POI with styled `<div>` (circle, icon, label, glow)
- Use `new mapboxgl.Marker({ element: el, anchor: 'center' }).setLngLat([lng, lat]).addTo(map)`
- Mapbox handles all coordinate-to-screen projection internally

**Result:** Console logs confirmed markers were created and added to the map, but nothing visible on screen.

**Suspected cause:** `mapboxgl.Marker` adds DOM elements inside the Mapbox map container div. Flutter's `HtmlElementView` renders the map inside a platform view, but Flutter's own widget overlay renders in a separate layer ABOVE it. The marker DOM elements are sandwiched between the WebGL canvas and Flutter's overlay, effectively hidden.

**Key difference from Lovable:** The Lovable prototype is a pure React app where Mapbox has full control of the DOM. In Flutter web, the `HtmlElementView` creates a constrained rendering context.

---

## Attempt 5: Mapbox map.project() via JS Interop

**Status: FAILED — JS function not found at runtime**

**Approach:** Added `projectNyotaPoint(lng, lat)` JS function that calls `nyotaMap.project([lng, lat])` to get exact screen pixel coordinates. Called from Dart via `@JS('projectNyotaPoint')` interop.

**Result:** Runtime error: `NoSuchMethodError: tried to call a non-function, such as null: 'dart.global.projectNyotaPoint'`

This crashed the entire widget tree, causing a red error screen and no map rendering.

**Suspected cause:** The `web/index.html` changes may not have been picked up by the Flutter dev server (requires full restart, not hot restart). OR the script block has a loading order issue where the function isn't defined before Dart tries to call it. The `web/` directory was previously in `.gitignore` which may have caused stale file serving.

**Note:** This approach (using `map.project()`) is theoretically the correct solution. It would give pixel-perfect alignment because it uses Mapbox's own projection engine. The interop issue needs to be debugged — likely requires a full `flutter run` restart (not hot restart) to pick up index.html changes.

---

## Attempt 6: Direct JS Interop via Extension Types (map.project())

**Status: RESOLVED ✓ — confirmed working 2026-04-05**

**Approach:** Instead of defining a global JS function (`projectNyotaPoint`) and calling it via `@JS('projectNyotaPoint')` (which failed in Attempt 5 due to the function not being found at runtime), this approach accesses the `nyotaMap` global variable directly using `dart:js_interop` extension types:

```dart
@JS('nyotaMap')
external JSObject? get _nyotaMapGlobal;

extension type _MapboxPoint._(JSObject _) implements JSObject {
  external double get x;
  external double get y;
}

extension type _MapboxMapRef._(JSObject _) implements JSObject {
  external _MapboxPoint project(JSArray lngLat);
}
```

Then `mapboxProject(lng, lat)` wraps this in a try-catch and returns `({double x, double y})?`. The `EncounterNodeList` widget now accepts an optional `projectPoint` callback — when provided, it uses Mapbox's projection; when null (map not ready or non-web), it falls back to the manual Mercator math from Attempt 1.

**Why this should work:**
1. `nyotaMap` is set as a global `var` in index.html — it's a plain JS global, not a function that might not be defined yet
2. `@JS('nyotaMap')` is a direct property access on the JS global scope, not a function call — simpler interop
3. `map.project([lng, lat])` is Mapbox's own projection engine — accounts for Mercator, pitch, bearing, zoom, and perspective transform
4. The try-catch + null return means a crash is impossible — worst case it falls back to the old drifting math
5. No changes to index.html required — avoids the stale file issue from Attempt 5

**Files changed:**
- `lib/features/map/widgets/mapbox_web.dart` — replaced `_jsProjectPoint` with extension type approach
- `lib/features/map/widgets/encounter_node_list.dart` — added `projectPoint` callback, tries it first with fallback
- `lib/features/map/map_screen.dart` — passes `mapboxProject` as `projectPoint` when on web

**Key difference from Attempt 5:** Attempt 5 defined `projectNyotaPoint()` as a global function in index.html and called it via `@JS('projectNyotaPoint')`. The function wasn't found at runtime (stale index.html or load order). This attempt skips the middleman — it accesses the existing `nyotaMap` variable directly and calls `.project()` on it. The `nyotaMap` variable is already proven to work (all other interop functions use it successfully).

---

## Current Working State

**Using:** Attempt 6 (Mapbox `map.project()` via extension types) with Attempt 1 fallback

- POIs ARE visible ✓ (via Flutter widget overlay, same as before)
- POIs ARE interactive (proximity detection, flash) ✓
- POI drift: **FIXED** ✓ — POIs stay locked to map features during movement
- Falls back gracefully to manual math if map not ready ✓
- 3 POIs generated at 120° spacing, ~80m from player ✓

## Testing Checklist

1. **Full restart required:** Kill the Flutter dev server completely, then run `./run.sh` or `flutter run -d chrome --dart-define=MAPBOX_TOKEN=...`. Hot restart is NOT sufficient — the Dart VM needs to pick up the new interop types.
2. **Verify in browser console:** Open DevTools → Console → type `typeof nyotaMap` → should return `"object"` (not `"undefined"`).
3. **Generate POIs:** Open DEV panel → tap Generate POIs → 3 POIs should appear.
4. **Walk test:** Use WASD to move the player. POIs should stay locked to their map positions (buildings, roads) and NOT drift relative to tiles.
5. **Fallback test:** If POIs still drift, check console for errors from the `mapboxProject` catch block.

## Next Steps (if Attempt 6 doesn't work)

1. **Batch projection via JS:** Pass all POI coordinates to a single JS function that returns all screen positions in one call. Avoids per-frame interop overhead.

2. **CSS z-index override for markers (Attempt 4 variant):** Try adding markers with extremely high z-index and `!important` CSS to break through Flutter's platform view compositing.

3. **Mapbox GL JS popup/overlay API:** Use `map.addControl()` or custom overlays that Mapbox renders differently from markers.

4. **Hybrid: invisible Mapbox source + Flutter overlay with map.project():** Add POIs as a GeoJSON source (for future click handling) but render visuals via Flutter overlay using `map.project()` for positioning.
