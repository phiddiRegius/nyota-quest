import 'quest_location.dart';

/// A quest tied to a location.
class Quest {
  final String id;
  final String locationId;
  final String title;
  final String? description;
  final String questType; // 'visit', 'photo', 'challenge', 'multi_stop'
  final int difficulty;   // 1-5
  final int xpReward;
  final int stardustReward;
  final bool active;
  final bool completedByUser; // Computed per-request
  final DateTime createdAt;

  // Joined from location (populated by queries)
  final QuestLocation? location;

  const Quest({
    required this.id,
    required this.locationId,
    required this.title,
    this.description,
    this.questType = 'visit',
    this.difficulty = 1,
    this.xpReward = 50,
    this.stardustReward = 20,
    this.active = true,
    this.completedByUser = false,
    required this.createdAt,
    this.location,
  });

  factory Quest.fromJson(Map<String, dynamic> json, {QuestLocation? location}) {
    return Quest(
      id: json['id'] as String,
      locationId: json['location_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      questType: json['quest_type'] as String? ?? 'visit',
      difficulty: json['difficulty'] as int? ?? 1,
      xpReward: json['xp_reward'] as int? ?? 50,
      stardustReward: json['stardust_reward'] as int? ?? 20,
      active: json['active'] as bool? ?? true,
      completedByUser: json['completed_by_user'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      location: location,
    );
  }
}
