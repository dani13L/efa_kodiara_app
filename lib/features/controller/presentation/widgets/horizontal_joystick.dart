import 'package:flutter/material.dart';

class HorizontalJoystick extends StatefulWidget {
  final Function(double value) onChanged;
  final String label;

  const HorizontalJoystick({
    super.key,
    required this.onChanged,
    this.label = 'STEER',
  });

  @override
  State<HorizontalJoystick> createState() => _HorizontalJoystickState();
}

class _HorizontalJoystickState extends State<HorizontalJoystick> {
  double _offsetX = 0;
  final double _trackWidth = 240.0;
  final double _trackHeight = 80.0;
  final double _handleWidth = 60.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanStart: (_) {
            setState(() {
              _offsetX = 0;
            });
          },
          onPanUpdate: (details) {
            setState(() {
              final radius = (_trackWidth - _handleWidth) / 2;
              _offsetX = (_offsetX + details.delta.dx).clamp(-radius, radius);
              final normalizedValue =
                  _offsetX / radius; // -1.0 to 1.0 (Right is positive)
              widget.onChanged(normalizedValue);
            });
          },
          onPanEnd: (_) {
            setState(() {
              _offsetX = 0;
              widget.onChanged(0);
            });
          },
          onPanCancel: () {
            setState(() {
              _offsetX = 0;
              widget.onChanged(0);
            });
          },
          child: Container(
            width: _trackWidth,
            height: _trackHeight,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Track indicators (subtle markings)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    7,
                    (index) => Container(
                      width: 2,
                      height: index == 3 ? 40 : 20,
                      color: index == 3 ? Colors.white24 : Colors.white10,
                    ),
                  ),
                ),
                // Left/Right Icons
                Positioned(
                  left: 20,
                  child: Opacity(
                    opacity: 0.3,
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                Positioned(
                  right: 20,
                  child: Opacity(
                    opacity: 0.3,
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                // The Handle
                Transform.translate(
                  offset: Offset(_offsetX, 0),
                  child: Container(
                    width: _handleWidth,
                    height: _trackHeight - 12,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.grey[800]!, Colors.grey[700]!],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.8),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 3,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            width: 3,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
            letterSpacing: 3,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
