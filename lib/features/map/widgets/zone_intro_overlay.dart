import 'package:flutter/material.dart';
import '../../../core/constants.dart';

/// Zone intro overlay — shows city name (Chinese + English) centered
/// on screen, then fades out. Matches the Lovable prototype's
/// MapOverlays cinematic title: 2s visible → 1s fade → gone.
class ZoneIntroOverlay extends StatefulWidget {
  final String cityKey;
  final VoidCallback onComplete;

  const ZoneIntroOverlay({
    super.key,
    required this.cityKey,
    required this.onComplete,
  });

  @override
  State<ZoneIntroOverlay> createState() => _ZoneIntroOverlayState();
}

class _ZoneIntroOverlayState extends State<ZoneIntroOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();

    // Total 3s: fade in 0→0.1, hold 0.1→0.65, fade out 0.65→1.0
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _fadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.12, curve: Curves.easeOut),
    );

    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nameZh = AppConstants.cityNameZh[widget.cityKey] ?? '探索';
    final nameEn = AppConstants.cityNameEn[widget.cityKey] ?? 'EXPLORE';

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final opacity = (_fadeIn.value * _fadeOut.value).clamp(0.0, 1.0);

        return IgnorePointer(
          child: Container(
            color: Colors.transparent,
            child: Center(
              child: Opacity(
                opacity: opacity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Chinese characters — large
                    Text(
                      nameZh,
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 8,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.8),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // English name
                    Text(
                      nameEn,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w300,
                        color: Colors.white.withOpacity(0.8),
                        letterSpacing: 10,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
