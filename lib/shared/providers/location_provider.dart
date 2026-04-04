import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/supabase_client.dart';
import '../../core/constants.dart';
import '../models/quest_location.dart';

/// Current device GPS position.
final currentPositionProvider = FutureProvider<Position>((ref) async {
  if (AppConstants.devMode) {
    return Position(
      latitude: AppConstants.defaultLat,
      longitude: AppConstants.defaultLng,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever ||
      permission == LocationPermission.denied) {
    return Position(
      latitude: AppConstants.defaultLat,
      longitude: AppConstants.defaultLng,
      timestamp: DateTime.now(),
      accuracy: 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  return await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
    ),
  );
});

/// Nearby quest locations, fetched from Supabase using PostGIS.
/// In dev mode this is unused — map_screen generates fixed POIs instead.
final nearbyLocationsProvider =
    FutureProvider.family<List<QuestLocation>, ({double lat, double lng})>(
  (ref, coords) async {
    if (AppConstants.devMode) return [];

    final response = await SupabaseClientHelper.client.rpc(
      'get_nearby_locations',
      params: {
        'user_lat': coords.lat,
        'user_lng': coords.lng,
        'radius_km': 5.0,
      },
    );

    final data = response as List<dynamic>;
    return data
        .map((json) => QuestLocation.fromJson(json as Map<String, dynamic>))
        .toList();
  },
);
