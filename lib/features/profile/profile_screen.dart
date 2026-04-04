import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../shared/providers/user_provider.dart';
import '../../shared/providers/auth_provider.dart';
import '../../shared/models/app_user.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (user) {
            if (user == null) return const Center(child: Text('Not logged in'));

            return Column(
              children: [
                // ── Header ──
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'My Journey',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),

                // ── Tab bar (Profile / Journal / History) ──
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: NyotaTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white38,
                    labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    tabs: const [
                      Tab(icon: Icon(Icons.person_outline, size: 16), text: 'Profile'),
                      Tab(icon: Icon(Icons.menu_book, size: 16), text: 'Journal'),
                      Tab(icon: Icon(Icons.history, size: 16), text: 'History'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Tab content ──
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _ProfileTab(user: user),
                      const _JournalTab(),
                      const _HistoryTab(),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
// PROFILE TAB — Explorer identity + game progression
// ═══════════════════════════════════════════
class _ProfileTab extends StatelessWidget {
  final AppUser user;

  const _ProfileTab({required this.user});

  // Derive archetype from user's dominant category (placeholder — will be data-driven)
  String get _archetype => 'View Hunter';
  String get _archetypeDescription =>
      AppConstants.archetypeDescriptions[_archetype] ?? 'Exploring the unknown';

  @override
  Widget build(BuildContext context) {
    final archetypeColor = NyotaTheme.archetypeColor(_archetype);
    final rankColor = NyotaTheme.rankColor(user.rankIndex);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // ── Explorer badge (from Lovable's ExplorerProfile) ──
          _ExplorerBadge(
            archetype: _archetype,
            archetypeColor: archetypeColor,
          ),
          const SizedBox(height: 12),

          // Archetype name
          Text(
            _archetype,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: archetypeColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _archetypeDescription,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
          ),
          const SizedBox(height: 16),

          // ── Quick stats row (from Lovable) ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StatPill(icon: Icons.place, value: '—', label: 'visited'),
              const SizedBox(width: 16),
              _StatPill(icon: Icons.route, value: '—', label: 'wandered'),
              const SizedBox(width: 16),
              _StatPill(icon: Icons.schedule, value: '—', label: 'exploring'),
            ],
          ),
          const SizedBox(height: 24),

          // ── Rank + XP progress (game progression) ──
          _RankProgressCard(user: user, rankColor: rankColor),
          const SizedBox(height: 16),

          // ── Currency row ──
          Row(
            children: [
              Expanded(
                child: _CurrencyCard(
                  icon: Icons.star,
                  label: 'Stardust',
                  value: user.stardust,
                  color: NyotaTheme.stardustGold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CurrencyCard(
                  icon: Icons.hexagon_outlined,
                  label: 'Nova Coins',
                  value: user.novaCoins,
                  color: NyotaTheme.novaBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Collection stats (from Lovable Journey) ──
          Row(
            children: [
              Expanded(child: _CollectionStat(
                icon: Icons.bookmark, label: 'Saved',
                value: '—', color: NyotaTheme.savedColor,
              )),
              const SizedBox(width: 10),
              Expanded(child: _CollectionStat(
                icon: Icons.calendar_today, label: 'Planned',
                value: '—', color: NyotaTheme.plannedColor,
              )),
              const SizedBox(width: 10),
              Expanded(child: _CollectionStat(
                icon: Icons.check_circle, label: 'Visited',
                value: '—', color: NyotaTheme.visitedColor,
              )),
            ],
          ),
          const SizedBox(height: 24),

          // ── Titles & active title ──
          if (user.activeTitle != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: NyotaTheme.surfaceCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(
                children: [
                  Icon(Icons.military_tech, color: NyotaTheme.stardustGold, size: 20),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Active Title',
                          style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
                      Text(user.activeTitle!,
                          style: TextStyle(fontWeight: FontWeight.w600, color: NyotaTheme.stardustGold)),
                    ],
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.3), size: 18),
                ],
              ),
            ),
          const SizedBox(height: 24),

          // Sign out
          if (!AppConstants.devMode)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await signOut();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Sign Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white38,
                  side: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
              ),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Circular badge with breathing ring — from Lovable ExplorerProfile.
class _ExplorerBadge extends StatefulWidget {
  final String archetype;
  final Color archetypeColor;

  const _ExplorerBadge({required this.archetype, required this.archetypeColor});

  @override
  State<_ExplorerBadge> createState() => _ExplorerBadgeState();
}

class _ExplorerBadgeState extends State<_ExplorerBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData get _archetypeIcon {
    switch (widget.archetype) {
      case 'History Seeker': return Icons.account_balance;
      case 'Nature Soul': return Icons.park;
      case 'Flavor Chaser': return Icons.restaurant;
      case 'View Hunter': return Icons.landscape;
      case 'Night Explorer': return Icons.nightlight;
      case 'Urban Drifter': return Icons.directions_transit;
      default: return Icons.explore;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + _controller.value * 0.05;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.archetypeColor.withOpacity(0.5),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.archetypeColor.withOpacity(0.15),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 47,
              backgroundColor: widget.archetypeColor.withOpacity(0.1),
              child: Icon(
                _archetypeIcon,
                size: 40,
                color: widget.archetypeColor.withOpacity(0.8),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatPill({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white54),
            const SizedBox(width: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
      ],
    );
  }
}

class _RankProgressCard extends StatelessWidget {
  final AppUser user;
  final Color rankColor;

  const _RankProgressCard({required this.user, required this.rankColor});

  @override
  Widget build(BuildContext context) {
    final xpNeeded = AppConstants.xpPerTier[user.rankIndex][user.tier - 1];
    final progress = (user.xp / xpNeeded).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: rankColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: rankColor.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: rankColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  user.rankDisplay,
                  style: TextStyle(color: rankColor, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
              if (user.prestigeStars > 0) ...[
                const SizedBox(width: 8),
                ...List.generate(
                  user.prestigeStars,
                  (_) => Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: Icon(Icons.star, size: 14, color: NyotaTheme.legendaryGold),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                '${user.xp} / $xpNeeded XP',
                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.05),
              valueColor: AlwaysStoppedAnimation<Color>(rankColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;

  const _CurrencyCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$value', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
            ],
          ),
        ],
      ),
    );
  }
}

class _CollectionStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _CollectionStat({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: NyotaTheme.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.4))),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════
// JOURNAL TAB — placeholder
// ═══════════════════════════════════════════
class _JournalTab extends StatelessWidget {
  const _JournalTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 48, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 12),
          Text('Your journal is empty', style: TextStyle(color: Colors.white.withOpacity(0.4))),
          const SizedBox(height: 4),
          Text('Complete quests to fill your story', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.25))),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════
// HISTORY TAB — placeholder
// ═══════════════════════════════════════════
class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 48, color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 12),
          Text('No history yet', style: TextStyle(color: Colors.white.withOpacity(0.4))),
          const SizedBox(height: 4),
          Text('Your exploration timeline will appear here', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.25))),
        ],
      ),
    );
  }
}
