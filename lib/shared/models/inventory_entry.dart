import 'item.dart';

/// A single item in the player's inventory.
class InventoryEntry {
  final String id;
  final String userId;
  final String itemId;
  final bool equipped;
  final DateTime obtainedAt;

  // Joined from items table
  final Item? item;

  const InventoryEntry({
    required this.id,
    required this.userId,
    required this.itemId,
    this.equipped = false,
    required this.obtainedAt,
    this.item,
  });

  factory InventoryEntry.fromJson(Map<String, dynamic> json, {Item? item}) {
    return InventoryEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      itemId: json['item_id'] as String,
      equipped: json['equipped'] as bool? ?? false,
      obtainedAt: DateTime.parse(json['obtained_at'] as String),
      item: item ?? (json['items'] != null ? Item.fromJson(json['items']) : null),
    );
  }
}
