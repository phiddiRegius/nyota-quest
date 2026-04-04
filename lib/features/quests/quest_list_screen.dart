import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../shared/providers/location_provider.dart';
import '../../shared/providers/quest_provider.dart';
import '../../shared/models/quest.dart';

class QuestListScreen extends ConsumerWidget {
  const QuestListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positionAsync = ref.watch(currentPositionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Quest filters (type, difficulty, distance)
            },
          ),
        ],
      ),
      body: positionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Location unavailable: $e')),
        data: (position) {
          final questsAsync = ref.watch(
            nearbyQuestsProvider((lat: position.latitude, lng: position.longitude)),
          );

          return questsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _ErrorView(
              message: e.toString(),
              onRetry: () => ref.invalidate(
                nearbyQuestsProvider((lat: position.latitude, lng: position.longitude)),
              ),
            ),
            data: (quests) {
              if (quests.isEmpty) {
                return const _EmptyView();
              }

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(
                    nearbyQuestsProvider((lat: position.latitude, lng: position.longitude)),
                  );
                },
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: quests.length,
                  itemBuilder: (context, index) => _QuestCard(quest: quests[index]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _QuestCard extends StatelessWidget {
  final Quest quest;

  const _QuestCard({required this.quest});

  Color _difficultyColor() {
    switch (quest.difficulty) {
      case 1:
        return NyotaTheme.questGreen;
      case 2:
        return Colors.amber;
      case 3:
        return Colors.orange;
      case 4:
        return NyotaTheme.epicPurple;
      case 5:
        return NyotaTheme.legendaryGold;
      default:
        return Colors.grey;
    }
  }

  String _difficultyLabel() {
    switch (quest.difficulty) {
      case 1:
        return 'Easy';
      case 2:
        return 'Medium';
      case 3:
        return 'Hard';
      case 4:
        return 'Epic';
      case 5:
        return 'Legendary';
      default:
        return 'Unknown';
    }
  }

  IconData _questTypeIcon() {
    switch (quest.questType) {
      case 'visit':
        return Icons.place;
      case 'photo':
        return Icons.camera_alt;
      case 'trivia':
        return Icons.quiz;
      case 'chain':
        return Icons.link;
      default:
        return Icons.explore;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.go('/quests/${quest.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Quest type icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _difficultyColor().withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _questTypeIcon(),
                  color: _difficultyColor(),
                ),
              ),
              const SizedBox(width: 16),

              // Quest info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quest.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quest.description ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _Tag(
                          label: _difficultyLabel(),
                          color: _difficultyColor(),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.auto_awesome,
                            size: 14, color: NyotaTheme.stardustGold),
                        const SizedBox(width: 2),
                        Text(
                          '${quest.xpReward} XP',
                          style: const TextStyle(fontSize: 11),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.star,
                            size: 14, color: NyotaTheme.stardustGold),
                        const SizedBox(width: 2),
                        Text(
                          '${quest.stardustReward}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Completion indicator
              if (quest.completedByUser)
                const Icon(Icons.check_circle, color: Colors.green, size: 24)
              else
                const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.explore_off, size: 64, color: Colors.grey.shade600),
            const SizedBox(height: 16),
            const Text('No quests nearby', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(
              'Move around to discover new quests\nor check back later!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
