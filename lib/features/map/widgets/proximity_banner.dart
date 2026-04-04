import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../core/constants.dart';
import '../../../shared/models/quest_location.dart';

/// Shows when user is close to a quest location — displays name,
/// distance, and available quest count. Tap to trigger encounter.
class ProximityBanner extends StatelessWidget {
  final QuestLocation location;
  final double distanceMeters;
  final VoidCallback onTap;

  const ProximityBanner({
    super.key,
    required this.location,
    required this.distanceMeters,
    required this.onTap,
  });

  String get _distanceLabel {
    if (distanceMeters < 50) return 'You\'re here';
    if (distanceMeters < 1000) return '${distanceMeters.round()}m away';
    return '${(distanceMeters / 1000).toStringAsFixed(1)}km away';
  }

  Color get _categoryColor {
    final cat = location.categories?.firstOrNull ?? '';
    return NyotaTheme.categoryColor(cat);
  }

  bool get _isImmediate => distanceMeters < AppConstants.proximityImmediate;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _isImmediate
              ? _categoryColor.withOpacity(0.15)
              : NyotaTheme.glassDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isImmediate
                ? _categoryColor.withOpacity(0.4)
                : Colors.white.withOpacity(0.08),
          ),
          boxShadow: _isImmediate
              ? [
                  BoxShadow(
                    color: _categoryColor.withOpacity(0.2),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _categoryColor.withOpacity(0.15),
              ),
              child: Icon(
                Icons.place,
                color: _categoryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    location.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (location.nameZh != null)
                    Text(
                      location.nameZh!,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    _distanceLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: _isImmediate
                          ? _categoryColor
                          : Colors.white.withOpacity(0.4),
                      fontWeight: _isImmediate ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),

            // Action hint
            if (_isImmediate)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _categoryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 12,
                    color: _categoryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              Icon(
                Icons.chevron_right,
                color: Colors.white.withOpacity(0.3),
              ),
          ],
        ),
      ),
    );
  }
}
