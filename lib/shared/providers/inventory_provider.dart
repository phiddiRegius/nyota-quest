import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/supabase_client.dart';
import '../models/inventory_entry.dart';

// ── Mock inventory for dev mode ──
final _mockInventory = [
  InventoryEntry.fromJson({
    'id': 'inv-001', 'user_id': 'dev-user-001', 'item_id': 'item-001',
    'equipped': true, 'obtained_at': '2026-04-04T00:00:00Z',
    'items': {'id': 'item-001', 'name': 'Explorer Hat', 'slot': 'hat', 'rarity': 'common', 'created_at': '2026-04-04T00:00:00Z'},
  }),
  InventoryEntry.fromJson({
    'id': 'inv-002', 'user_id': 'dev-user-001', 'item_id': 'item-002',
    'equipped': false, 'obtained_at': '2026-04-04T00:00:00Z',
    'items': {'id': 'item-002', 'name': 'Shanghai Skyline Frame', 'slot': 'frame', 'rarity': 'uncommon', 'created_at': '2026-04-04T00:00:00Z'},
  }),
  InventoryEntry.fromJson({
    'id': 'inv-003', 'user_id': 'dev-user-001', 'item_id': 'item-003',
    'equipped': false, 'obtained_at': '2026-04-04T00:00:00Z',
    'items': {'id': 'item-003', 'name': 'Golden Lantern Effect', 'slot': 'effect', 'rarity': 'rare', 'created_at': '2026-04-04T00:00:00Z'},
  }),
  InventoryEntry.fromJson({
    'id': 'inv-004', 'user_id': 'dev-user-001', 'item_id': 'item-004',
    'equipped': true, 'obtained_at': '2026-04-04T00:00:00Z',
    'items': {'id': 'item-004', 'name': 'Wanderer\'s Cloak', 'slot': 'outfit', 'rarity': 'common', 'created_at': '2026-04-04T00:00:00Z'},
  }),
  InventoryEntry.fromJson({
    'id': 'inv-005', 'user_id': 'dev-user-001', 'item_id': 'item-005',
    'equipped': false, 'obtained_at': '2026-04-04T00:00:00Z',
    'items': {'id': 'item-005', 'name': 'Jade Dragon Badge', 'slot': 'badge', 'rarity': 'epic', 'created_at': '2026-04-04T00:00:00Z'},
  }),
];

/// All inventory items for the current user (joined with item details).
final inventoryProvider = FutureProvider<List<InventoryEntry>>((ref) async {
  if (AppConstants.devMode) return _mockInventory;

  final user = SupabaseClientHelper.currentUser;
  if (user == null) return [];

  final response = await SupabaseClientHelper.table('inventory')
      .select('*, items(*)')
      .eq('user_id', user.id)
      .order('obtained_at', ascending: false);

  final data = response as List<dynamic>;
  return data
      .map((json) => InventoryEntry.fromJson(json as Map<String, dynamic>))
      .toList();
});

/// Currently equipped items for the user.
final equippedItemsProvider = FutureProvider<List<InventoryEntry>>((ref) async {
  if (AppConstants.devMode) {
    return _mockInventory.where((e) => e.equipped).toList();
  }

  final user = SupabaseClientHelper.currentUser;
  if (user == null) return [];

  final response = await SupabaseClientHelper.table('inventory')
      .select('*, items(*)')
      .eq('user_id', user.id)
      .eq('equipped', true);

  final data = response as List<dynamic>;
  return data
      .map((json) => InventoryEntry.fromJson(json as Map<String, dynamic>))
      .toList();
});

/// Equip or unequip an item.
Future<void> toggleEquip({
  required String inventoryId,
  required bool equip,
}) async {
  await SupabaseClientHelper.table('inventory')
      .update({'equipped': equip})
      .eq('id', inventoryId);
}

/// Force-refresh inventory (call after receiving rewards).
final inventoryRefreshProvider = Provider<void Function()>((ref) {
  return () {
    ref.invalidate(inventoryProvider);
    ref.invalidate(equippedItemsProvider);
  };
});
