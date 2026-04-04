import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../shared/models/quest_location.dart';

/// Horizontal scroll of contextual filter chips below the search bar.
/// Adapts based on proximity (shows "Nearby" count, "Quests", "Open now", etc.)
class ContextualChips extends StatelessWidget {
  final QuestLocation? nearestLocation;
  final double nearestDistance;

  const ContextualChips({
    super.key,
    this.nearestLocation,
    required this.nearestDistance,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _Chip(
            icon: Icons.near_me,
            label: 'Nearby',
            active: true,
          ),
          const SizedBox(width: 8),
          _Chip(
            icon: Icons.auto_awesome,
            label: 'Quests',
            active: false,
          ),
          const SizedBox(width: 8),
          _Chip(
            icon: Icons.schedule,
            label: 'Open now',
            active: false,
          ),
          const SizedBox(width: 8),
          _Chip(
            icon: Icons.local_activity,
            label: 'Events',
            active: false,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _Chip({
    required this.icon,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active
            ? NyotaTheme.stardustGold.withOpacity(0.2)
            : NyotaTheme.glassDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active
              ? NyotaTheme.stardustGold.withOpacity(0.4)
              : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: active ? NyotaTheme.stardustGold : Colors.white54,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: active ? NyotaTheme.stardustGold : Colors.white54,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
