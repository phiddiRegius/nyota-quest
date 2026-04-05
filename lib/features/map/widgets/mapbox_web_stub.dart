/// Stub for non-web platforms — provides no-op implementations of
/// the Mapbox JS interop functions so the code compiles everywhere.

void mapboxSetPois(String geojsonString) {}
void mapboxClearPois() {}
void mapboxUpdatePois(String geojsonString) {}
({double x, double y})? mapboxProject(double lng, double lat) => null;
