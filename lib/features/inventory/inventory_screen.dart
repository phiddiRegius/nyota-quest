import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../shared/providers/inventory_provider.dart';
import '../../shared/models/inventory_entry.dart';
import '../../shared/models/item.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.checkroom),
            tooltip: 'Equipped',
            onPressed: () {
              // TODO: Show equipped items overlay
            },
          ),
        ],
      ),
      body: inventoryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text('Error: $e'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => ref.invalidate(inventoryProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (entries) {
          if (entries.isEmpty) {
            return const _EmptyInventory();
          }

          // Group by slot
          final grouped = <String, List<InventoryEntry>>{};
          for (final entry in entries) {
            final slot = entry.item?.slot ?? 'unknown';
            grouped.putIfAbsent(slot, () => []).add(entry);
          }

          final slots = grouped.keys.toList()..sort();

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(inventoryProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: slots.length,
              itemBuilder: (context, index) {
                final slot = slots[index];
                final items = grouped[slot]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (index > 0) const SizedBox(height: 24),
                    _SlotHeader(slot: slot, count: items.length),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) =>
                          _ItemTile(entry: items[i], ref: ref),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _SlotHeader extends StatelessWidget {
  final String slot;
  final int count;

  const _SlotHeader({required this.slot, required this.count});

  IconData _slotIcon() {
    switch (slot) {
      case 'hat':
        return Icons.face_retouching_natural;
      case 'outfit':
        return Icons.checkroom;
      case 'companion':
        return Icons.pets;
      case 'background':
        return Icons.landscape;
      case 'frame':
        return Icons.crop_square;
      case 'effect':
        return Icons.auto_awesome;
      case 'badge':
        return Icons.military_tech;
      default:
        return Icons.inventory_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(_slotIcon(), size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          '${slot[0].toUpperCase()}${slot.substring(1)}s',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(width: 6),
        Text(
          '($count)',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),
      ],
    );
  }
}

class _ItemTile extends StatelessWidget {
  final InventoryEntry entry;
  final WidgetRef ref;

  const _ItemTile({required this.entry, required this.ref});

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final rarityColor = item != null
        ? NyotaTheme.rarityColor(item.rarity)
        : Colors.grey;

    return GestureDetector(
      onTap: () => _showItemDetail(context),
      child: Container(
        decoration: BoxDecoration(
          color: rarityColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: entry.equipped
                ? rarityColor
                : rarityColor.withOpacity(0.2),
            width: entry.equipped ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Placeholder sprite
            Icon(
              Icons.auto_awesome,
              size: 32,
              color: rarityColor.withOpacity(0.6),
            ),
            const SizedBox(height: 4),
            Text(
              item?.name ?? '???',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: rarityColor),
              textAlign: TextAlign.center,
            ),
            if (entry.equipped)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'EQUIPPED',
                  style: TextStyle(
                    fontSize: 8,
                    color: rarityColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showItemDetail(BuildContext context) {
    final item = entry.item;
    if (item == null) return;

    final rarityColor = NyotaTheme.rarityColor(item.rarity);

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 64, color: rarityColor),
            const SizedBox(height: 12),
            Text(
              item.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: rarityColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '${item.rarity.toUpperCase()} ${item.slot}',
              style: TextStyle(color: Colors.grey.shade400),
            ),
            if (item.isEventExclusive) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: NyotaTheme.eventHolo.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'EVENT EXCLUSIVE',
                  style: TextStyle(
                    fontSize: 11,
                    color: NyotaTheme.eventHolo,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  await toggleEquip(
                    inventoryId: entry.id,
                    equip: !entry.equipped,
                  );
                  ref.read(inventoryRefreshProvider)();
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(entry.equipped ? 'Unequip' : 'Equip'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _EmptyInventory extends StatelessWidget {
  const _EmptyInventory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.backpack_outlined, size: 80, color: Colors.grey.shade700),
            const SizedBox(height: 16),
            Text(
              'Your pack is empty',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Complete quests to earn items\nand cosmetics!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
