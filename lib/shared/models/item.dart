/// A collectible item (cosmetic, badge, companion accessory, etc.)
class Item {
  final String id;
  final String name;
  final String? description;
  final String? spriteUrl;
  final String slot;    // 'hat', 'outfit', 'companion', 'background', 'frame', 'effect', 'badge'
  final String rarity;  // 'common', 'uncommon', 'rare', 'epic', 'legendary', 'event'
  final String? eventId;
  final DateTime createdAt;

  const Item({
    required this.id,
    required this.name,
    this.description,
    this.spriteUrl,
    this.slot = 'badge',
    this.rarity = 'common',
    this.eventId,
    required this.createdAt,
  });

  bool get isEventExclusive => eventId != null;

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      spriteUrl: json['sprite_url'] as String?,
      slot: json['slot'] as String? ?? 'badge',
      rarity: json['rarity'] as String? ?? 'common',
      eventId: json['event_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
