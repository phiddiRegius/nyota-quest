import 'package:flutter/material.dart';
import '../../../app/theme.dart';

/// Pulsing user location marker — matches Lovable prototype's
/// three-ring design (outer ping, middle glow, inner dot).
class UserMarker extends StatefulWidget {
  const UserMarker({super.key});

  @override
  State<UserMarker> createState() => _UserMarkerState();
}

class _UserMarkerState extends State<UserMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ping ring (expanding + fading)
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + _controller.value * 1.5,
                child: Opacity(
                  opacity: (1.0 - _controller.value) * 0.3,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: NyotaTheme.stardustGold,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Middle glow ring
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: NyotaTheme.stardustGold.withOpacity(0.15),
            ),
          ),

          // Inner solid dot
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: NyotaTheme.stardustGold,
              boxShadow: [
                BoxShadow(
                  color: NyotaTheme.stardustGold.withOpacity(0.6),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.person,
              size: 12,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
