import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Virtual joystick for map movement — ported from Lovable prototype's
/// MovementJoystick component. D-pad style with directional buttons.
class MovementJoystick extends StatefulWidget {
  final void Function(double dx, double dy) onMove;

  const MovementJoystick({super.key, required this.onMove});

  @override
  State<MovementJoystick> createState() => _MovementJoystickState();
}

class _MovementJoystickState extends State<MovementJoystick> {
  Timer? _moveTimer;

  void _startMoving(double dx, double dy) {
    widget.onMove(dx, dy);
    _moveTimer?.cancel();
    _moveTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      widget.onMove(dx, dy);
    });
  }

  void _stopMoving() {
    _moveTimer?.cancel();
    _moveTimer = null;
  }

  @override
  void dispose() {
    _moveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.4),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),

          // Up
          Positioned(
            top: 4,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_up,
              onStart: () => _startMoving(0, 1),
              onEnd: _stopMoving,
            ),
          ),

          // Down
          Positioned(
            bottom: 4,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_down,
              onStart: () => _startMoving(0, -1),
              onEnd: _stopMoving,
            ),
          ),

          // Left
          Positioned(
            left: 4,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_left,
              onStart: () => _startMoving(-1, 0),
              onEnd: _stopMoving,
            ),
          ),

          // Right
          Positioned(
            right: 4,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_right,
              onStart: () => _startMoving(1, 0),
              onEnd: _stopMoving,
            ),
          ),

          // Center dot
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }
}

class _DpadButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  const _DpadButton({
    required this.icon,
    required this.onStart,
    required this.onEnd,
  });

  @override
  State<_DpadButton> createState() => _DpadButtonState();
}

class _DpadButtonState extends State<_DpadButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        widget.onStart();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onEnd();
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        widget.onEnd();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _pressed
              ? Colors.white.withOpacity(0.25)
              : Colors.white.withOpacity(0.1),
        ),
        child: Icon(
          widget.icon,
          color: Colors.white.withOpacity(_pressed ? 0.9 : 0.5),
          size: 22,
        ),
      ),
    );
  }
}
