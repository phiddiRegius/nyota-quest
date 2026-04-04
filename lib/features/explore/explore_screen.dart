import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../shared/providers/location_provider.dart';
import '../../shared/providers/quest_provider.dart';
import '../../shared/models/quest.dart';
import '../../shared/models/quest_location.dart';
import 'package:go_router/go_router.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String _selectedCategory = 'all';
  String _searchQuery = '';

  /// Time-aware editorial mood — from Lovable prototype.
  String get _editorialMood {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 10) return 'morning-light';
    if (hour >= 10 && hour < 16) return 'right-now';
    if (hour >= 16 && hour < 19) return 'golden-hour';
    return 'after-dark';
  }

  String get _moodGreeting {
    switch (_editorialMood) {
      case 'morning-light':
        return 'Good morning';
      case 'right-now':
        return 'Discover';
      case 'golden-hour':
        return 'Golden hour';
      case 'after-dark':
        return 'Night awaits';
      default:
        return 'Discover';
    }
  }

  String get _moodSubtitle {
    switch (_editorialMood) {
      case 'morning-light':
        return 'The city is waking up';
      case 'right-now':
        return 'Curated for this moment';
      case 'golden-hour':
        return 'Chase the light before it fades';
      case 'after-dark':
        return 'The city reveals itself differently';
      default:
        return 'Curated for this moment';
    }
  }

  @override
  Widget build(BuildContext context) {
    final positionAsync = ref.watch(currentPositionProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: NyotaTheme.stardustGold, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          _moodGreeting,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _moodSubtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Search ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: NyotaTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: TextField(
                          onChanged: (val) => setState(() => _searchQuery = val),
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Search places in China...',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                            prefixIcon: Icon(Icons.search, size: 20,
                                color: Colors.white.withOpacity(0.3)),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: NyotaTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: Icon(Icons.tune, size: 20, color: Colors.white.withOpacity(0.5)),
                    ),
                  ],
                ),
              ),
            ),

            // ── Category pills ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _CategoryPill(
                        icon: Icons.auto_awesome,
                        label: 'All',
                        selected: _selectedCategory == 'all',
                        onTap: () => setState(() => _selectedCategory = 'all'),
                      ),
                      _CategoryPill(
                        icon: Icons.account_balance,
                        label: 'Culture',
                        color: NyotaTheme.categoryColors['culture'],
                        selected: _selectedCategory == 'culture',
                        onTap: () => setState(() => _selectedCategory = 'culture'),
                      ),
                      _CategoryPill(
                        icon: Icons.landscape,
                        label: 'Views',
                        color: NyotaTheme.categoryColors['scenic'],
                        selected: _selectedCategory == 'scenic',
                        onTap: () => setState(() => _selectedCategory = 'scenic'),
                      ),
                      _CategoryPill(
                        icon: Icons.park,
                        label: 'Nature',
                        color: NyotaTheme.categoryColors['nature'],
                        selected: _selectedCategory == 'nature',
                        onTap: () => setState(() => _selectedCategory = 'nature'),
                      ),
                      _CategoryPill(
                        icon: Icons.restaurant,
                        label: 'Food',
                        color: NyotaTheme.categoryColors['food'],
                        selected: _selectedCategory == 'food',
                        onTap: () => setState(() => _selectedCategory = 'food'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Quest cards (replaces editorial cards) ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text(
                  'Active Quests',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),

            positionAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('$e')),
              ),
              data: (position) {
                final lat = AppConstants.devMode
                    ? AppConstants.defaultLat : position.latitude;
                final lng = AppConstants.devMode
                    ? AppConstants.defaultLng : position.longitude;
                final questsAsync = ref.watch(
                  nearbyQuestsProvider((lat: lat, lng: lng)),
                );

                return questsAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (e, _) => SliverToBoxAdapter(child: Text('$e')),
                  data: (quests) {
                    var filtered = quests;

                    // Category filter
                    if (_selectedCategory != 'all') {
                      // Filter by quest type or match later with location categories
                    }

                    // Search filter
                    if (_searchQuery.isNotEmpty) {
                      final q = _searchQuery.toLowerCase();
                      filtered = filtered.where((quest) =>
                          quest.title.toLowerCase().contains(q) ||
                          (quest.description?.toLowerCase().contains(q) ?? false)
                      ).toList();
                    }

                    if (filtered.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(Icons.explore_off, size: 48,
                                  color: Colors.grey.shade700),
                              const SizedBox(height: 12),
                              const Text('No quests found nearby'),
                            ],
                          ),
                        ),
                      );
                    }

                    // Horizontal featured row (top 3)
                    return SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Featured horizontal scroll
                          SizedBox(
                            height: 200,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: filtered.length.clamp(0, 5),
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (context, i) =>
                                  _FeaturedQuestCard(quest: filtered[i]),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Trending section
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _TrendingSection(quests: filtered),
                          ),

                          // Full quest list
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                            child: Text(
                              'All Nearby',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          ...filtered.map((quest) => Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 4),
                                child: _QuestListTile(quest: quest),
                              )),
                          const SizedBox(height: 100),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.icon,
    required this.label,
    this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? NyotaTheme.stardustGold;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c.withOpacity(0.2) : NyotaTheme.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? c.withOpacity(0.5) : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? c : Colors.white54),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? c : Colors.white54,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Large horizontal card — replaces Lovable's EditorialCard.
/// Shows quest with reward preview and category color accent.
class _FeaturedQuestCard extends StatelessWidget {
  final Quest quest;

  const _FeaturedQuestCard({required this.quest});

  @override
  Widget build(BuildContext context) {
    // Derive color from quest type
    final color = quest.difficulty >= 4
        ? NyotaTheme.epicPurple
        : quest.difficulty >= 3
            ? NyotaTheme.novaBlue
            : NyotaTheme.questGreen;

    return GestureDetector(
      onTap: () => context.go('/quests/${quest.id}'),
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: NyotaTheme.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Stack(
          children: [
            // Gradient background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withOpacity(0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quest type chip
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      quest.questType.toUpperCase(),
                      style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Spacer(),

                  Text(
                    quest.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    quest.description ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.5),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Reward preview
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 14, color: NyotaTheme.stardustGold),
                      const SizedBox(width: 3),
                      Text('${quest.xpReward} XP', style: const TextStyle(fontSize: 11)),
                      const SizedBox(width: 10),
                      Icon(Icons.star, size: 14, color: NyotaTheme.stardustGold),
                      const SizedBox(width: 3),
                      Text('${quest.stardustReward}', style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingSection extends StatelessWidget {
  final List<Quest> quests;

  const _TrendingSection({required this.quests});

  @override
  Widget build(BuildContext context) {
    // Show top 3 by XP reward as "trending"
    final trending = [...quests]..sort((a, b) => b.xpReward.compareTo(a.xpReward));
    final top = trending.take(3).toList();
    if (top.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NyotaTheme.surfaceCard.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department, size: 18, color: NyotaTheme.stardustGold),
              const SizedBox(width: 6),
              const Text('Trending Quests', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Icon(Icons.auto_awesome, size: 16, color: NyotaTheme.stardustGold),
            ],
          ),
          const SizedBox(height: 10),
          ...top.map((q) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: NyotaTheme.stardustGold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(q.title, style: const TextStyle(fontSize: 13))),
                    Text(
                      '${q.xpReward} XP',
                      style: TextStyle(fontSize: 11, color: NyotaTheme.stardustGold),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _QuestListTile extends StatelessWidget {
  final Quest quest;

  const _QuestListTile({required this.quest});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/quests/${quest.id}'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: NyotaTheme.surfaceCard.withOpacity(0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: NyotaTheme.questGreen.withOpacity(0.12),
              ),
              child: Icon(
                quest.questType == 'photo' ? Icons.camera_alt
                    : quest.questType == 'trivia' ? Icons.quiz
                    : quest.questType == 'chain' ? Icons.link
                    : Icons.place,
                color: NyotaTheme.questGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(quest.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    quest.description ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${quest.xpReward} XP',
                    style: TextStyle(fontSize: 12, color: NyotaTheme.stardustGold)),
                Text('${quest.stardustReward} ★',
                    style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.3))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
