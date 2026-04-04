import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../shared/providers/quest_provider.dart';
import '../../shared/providers/location_provider.dart';
import '../../shared/providers/user_provider.dart';

class QuestDetailScreen extends ConsumerWidget {
  final String questId;

  const QuestDetailScreen({super.key, required this.questId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questAsync = ref.watch(questDetailProvider(questId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quest Details'),
      ),
      body: questAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text('Error loading quest: $e'),
          ),
        ),
        data: (quest) {
          if (quest == null) {
            return const Center(child: Text('Quest not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quest header
                Text(
                  quest.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),

                // Quest type + difficulty
                Row(
                  children: [
                    _InfoChip(
                      icon: Icons.category,
                      label: quest.questType.toUpperCase(),
                      color: NyotaTheme.novaBlue,
                    ),
                    const SizedBox(width: 8),
                    _InfoChip(
                      icon: Icons.signal_cellular_alt,
                      label: 'Difficulty ${quest.difficulty}',
                      color: quest.difficulty >= 4
                          ? NyotaTheme.epicPurple
                          : NyotaTheme.questGreen,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Description
                Text(
                  quest.description ?? '',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade300,
                        height: 1.6,
                      ),
                ),
                const SizedBox(height: 24),

                // Rewards card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: NyotaTheme.stardustGold.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: NyotaTheme.stardustGold.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rewards',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: NyotaTheme.stardustGold,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _RewardItem(
                            icon: Icons.auto_awesome,
                            value: '${quest.xpReward}',
                            label: 'XP',
                          ),
                          const SizedBox(width: 24),
                          _RewardItem(
                            icon: Icons.star,
                            value: '${quest.stardustReward}',
                            label: 'Stardust',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Location info (if joined)
                if (quest.location != null) ...[
                  Text(
                    'Location',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: NyotaTheme.questGreen.withOpacity(0.15),
                      child: Icon(Icons.place, color: NyotaTheme.questGreen),
                    ),
                    title: Text(quest.location!.name),
                    subtitle: quest.location!.nameZh != null
                        ? Text(quest.location!.nameZh!)
                        : null,
                  ),
                  const SizedBox(height: 24),
                ],

                // Action button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: quest.completedByUser
                        ? null
                        : () => _onStartQuest(context, ref),
                    icon: Icon(quest.completedByUser
                        ? Icons.check_circle
                        : Icons.play_arrow),
                    label: Text(
                      quest.completedByUser ? 'Completed' : 'Start Quest',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _onStartQuest(BuildContext context, WidgetRef ref) async {
    // Get current position for geofence validation
    final position = await ref.read(currentPositionProvider.future);

    try {
      final result = await completeQuest(
        questId: questId,
        userLat: position.latitude,
        userLng: position.longitude,
      );

      if (context.mounted) {
        final success = result['success'] == true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Quest completed! +${result['xp_earned']} XP'
                  : result['message'] ?? 'Could not complete quest',
            ),
            backgroundColor: success ? NyotaTheme.questGreen : Colors.redAccent,
          ),
        );

        if (success) {
          // Refresh user data and quest state
          ref.read(userRefreshProvider)();
          ref.invalidate(questDetailProvider(questId));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}

class _RewardItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _RewardItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: NyotaTheme.stardustGold),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: Colors.grey.shade400)),
      ],
    );
  }
}
