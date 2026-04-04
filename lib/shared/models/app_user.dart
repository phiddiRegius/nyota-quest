/// NYOTA Quest user profile model.
class AppUser {
  final String id;
  final String? username;
  final int xp;
  final int stardust;
  final int novaCoins;
  final int rankIndex;    // 0=Wanderer, 1=Scout, 2=Pathfinder, 3=Vanguard, 4=Luminary
  final int tier;         // 1-10 within current rank
  final int prestigeStars;
  final String? activeTitle;
  final Map<String, dynamic>? avatarConfig;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    this.username,
    this.xp = 0,
    this.stardust = 0,
    this.novaCoins = 0,
    this.rankIndex = 0,
    this.tier = 1,
    this.prestigeStars = 0,
    this.activeTitle,
    this.avatarConfig,
    required this.createdAt,
  });

  String get rankName {
    const ranks = ['Wanderer', 'Scout', 'Pathfinder', 'Vanguard', 'Luminary'];
    return ranks[rankIndex.clamp(0, ranks.length - 1)];
  }

  String get rankDisplay => '$rankName $tier${'★' * prestigeStars}';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      username: json['username'] as String?,
      xp: json['xp'] as int? ?? 0,
      stardust: json['stardust'] as int? ?? 0,
      novaCoins: json['nova_coins'] as int? ?? 0,
      rankIndex: json['rank_index'] as int? ?? 0,
      tier: json['tier'] as int? ?? 1,
      prestigeStars: json['prestige_stars'] as int? ?? 0,
      activeTitle: json['active_title'] as String?,
      avatarConfig: json['avatar_config'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'xp': xp,
      'stardust': stardust,
      'nova_coins': novaCoins,
      'rank_index': rankIndex,
      'tier': tier,
      'prestige_stars': prestigeStars,
      'active_title': activeTitle,
      'avatar_config': avatarConfig,
    };
  }
}
