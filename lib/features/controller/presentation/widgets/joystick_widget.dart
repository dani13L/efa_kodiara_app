import 'dart:math';
import 'package:flutter/material.dart';

class CustomJoystick extends StatefulWidget {
  final Function(double x, double y) onDirectionChanged;
  final VoidCallback? onCenterTap;

  const CustomJoystick({
    super.key,
    required this.onDirectionChanged,
    this.onCenterTap,
  });

  @override
  State<CustomJoystick> createState() => _CustomJoystickState();
}

class _CustomJoystickState extends State<CustomJoystick> {
  Offset _dragPosition = Offset.zero;
  final double _joystickSize = 180.0; // Reduced from 220 to avoid overflow
  final double _handleSize = 70.0;    // Reduced from 80

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          final center = Offset(_joystickSize / 2, _joystickSize / 2);
          final localPosition = details.localPosition;
          final distance = (localPosition - center).distance;
          final radius = _joystickSize / 2;

          if (distance <= radius) {
            _dragPosition = localPosition - center;
          } else {
            final angle = atan2(localPosition.dy - center.dy, localPosition.dx - center.dx);
            _dragPosition = Offset(cos(angle) * radius, sin(angle) * radius);
          }
        });
        
        final x = _dragPosition.dx / (_joystickSize / 2);
        final y = _dragPosition.dy / (_joystickSize / 2);
        widget.onDirectionChanged(x, y);
      },
      onPanEnd: (_) {
        setState(() {
          _dragPosition = Offset.zero;
        });
        widget.onDirectionChanged(0, 0);
      },
      child: Container(
        width: _joystickSize,
        height: _joystickSize,
        decoration: BoxDecoration(
          color: Colors.grey[900],
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Direction indicators (subtle)
            Center(
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 40),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(width: 2, height: 10, color: Colors.white24),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(width: 2, height: 10, color: Colors.white24),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Container(width: 10, height: 2, color: Colors.white24),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(width: 10, height: 2, color: Colors.white24),
              ),
            ),
            
            // The Handle
            Positioned(
              left: (_joystickSize / 2 - _handleSize / 2) + _dragPosition.dx,
              top: (_joystickSize / 2 - _handleSize / 2) + _dragPosition.dy,
              child: GestureDetector(
                onTap: widget.onCenterTap,
                child: Container(
                  width: _handleSize,
                  height: _handleSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white,
                        Colors.grey[400]!,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
