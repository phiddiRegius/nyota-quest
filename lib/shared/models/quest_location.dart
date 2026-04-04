/// A real-world location with coordinates and metadata.
class QuestLocation {
  final String id;
  final String name;
  final String? nameZh;
  final String? description;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final List<String> categories;
  final double? signalScore; // Contradiction Engine score
  final String? creatorId;
  final String source; // 'xhs', 'creator', 'partner', 'seed'
  final String? firstExplorerId;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  const QuestLocation({
    required this.id,
    required this.name,
    this.nameZh,
    this.description,
    required this.latitude,
    required this.longitude,
    this.radiusMeters = 100,
    this.categories = const [],
    this.signalScore,
    this.creatorId,
    this.source = 'seed',
    this.firstExplorerId,
    this.metadata,
    required this.createdAt,
  });

  factory QuestLocation.fromJson(Map<String, dynamic> json) {
    // PostGIS returns geometry as GeoJSON or WKT.
    // With Supabase RPC we'll get lat/lng directly.
    return QuestLocation(
      id: json['id'] as String,
      name: json['name'] as String,
      nameZh: json['name_zh'] as String?,
      description: json['description'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      radiusMeters: json['radius_m'] as int? ?? 100,
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      signalScore: (json['signal_score'] as num?)?.toDouble(),
      creatorId: json['creator_id'] as String?,
      source: json['source'] as String? ?? 'seed',
      firstExplorerId: json['first_explorer_id'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
