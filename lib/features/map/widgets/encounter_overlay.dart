import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../shared/models/quest.dart';
import '../../../shared/models/quest_location.dart';

/// Full-screen encounter overlay — triggered when player reaches a quest location.
/// Phased reveal: intro (fade in) → moment (hero image + poetic text) → prompt (actions).
/// Merges Lovable's EncounterOverlay atmosphere with NYOTA Quest game rewards.
class EncounterOverlay extends StatefulWidget {
  final Quest quest;
  final QuestLocation? location;
  final VoidCallback onDismiss;

  const EncounterOverlay({
    super.key,
    required this.quest,
    this.location,
    required this.onDismiss,
  });

  @override
  State<EncounterOverlay> createState() => _EncounterOverlayState();
}

class _EncounterOverlayState extends State<EncounterOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;
  bool _showActions = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();

    // Show action buttons after a brief delay
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _showActions = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _poeticPrompt() {
    final category = widget.location?.categories?.firstOrNull ?? 'culture';
    switch (category) {
      case 'culture':
        return 'Stories carved in stone await your attention.';
      case 'nature':
        return 'The earth breathes softly here.';
      case 'food':
        return 'Every flavor tells a story of this place.';
      case 'scenic':
        return 'The horizon reveals itself to those who climb.';
      case 'nightlife':
        return 'The city whispers different truths after dark.';
      case 'waterfront':
        return 'Where water meets land, the city reflects.';
      case 'temple':
        return 'Centuries of devotion held in silence.';
      case 'garden':
        return 'Each path through the garden is a conversation.';
      default:
        return 'A moment worth discovering.';
    }
  }

  Color get _accentColor {
    final cat = widget.location?.categories?.firstOrNull ?? '';
    return NyotaTheme.categoryColor(cat);
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeIn,
      child: GestureDetector(
        onTap: widget.onDismiss,
        child: Container(
          color: Colors.black.withOpacity(0.7),
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: () {}, // Prevent dismiss when tapping card
                child: SlideTransition(
                  position: _slideUp,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: NyotaTheme.glassDark,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: _accentColor.withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _accentColor.withOpacity(0.15),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Category icon with glow
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _accentColor.withOpacity(0.15),
                            border: Border.all(
                              color: _accentColor.withOpacity(0.4),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            color: _accentColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Location name
                        Text(
                          widget.location?.name ?? 'Unknown Location',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (widget.location?.nameZh != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.location!.nameZh!,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),

                        // Poetic prompt
                        Text(
                          _poeticPrompt(),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.6),
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // Quest info
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(
                                widget.quest.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _accentColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.quest.description ?? '',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 10),
                              // Rewards row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.auto_awesome, size: 16,
                                      color: NyotaTheme.stardustGold),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${widget.quest.xpReward} XP',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(Icons.star, size: 16,
                                      color: NyotaTheme.stardustGold),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${widget.quest.stardustReward} Stardust',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Action buttons (appear after delay)
                        AnimatedOpacity(
                          opacity: _showActions ? 1 : 0,
                          duration: const Duration(milliseconds: 500),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () {
                                    // TODO: Complete quest
                                    widget.onDismiss();
                                  },
                                  icon: const Icon(Icons.explore),
                                  label: const Text('Begin Quest'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _accentColor,
                                    foregroundColor: Colors.black,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: widget.onDismiss,
                                child: Text(
                                  'Not now',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.4),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
