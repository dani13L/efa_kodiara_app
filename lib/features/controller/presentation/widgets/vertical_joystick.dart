import 'package:flutter/material.dart';

class VerticalJoystick extends StatefulWidget {
  final Function(double value) onChanged;
  final String label;

  const VerticalJoystick({
    super.key,
    required this.onChanged,
    this.label = 'DRIVE',
  });

  @override
  State<VerticalJoystick> createState() => _VerticalJoystickState();
}

class _VerticalJoystickState extends State<VerticalJoystick> {
  double _offsetY = 0;
  final double _trackHeight = 240.0;
  final double _trackWidth = 80.0;
  final double _handleHeight = 60.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanStart: (_) {
            setState(() {
              _offsetY = 0;
            });
          },
          onPanUpdate: (details) {
            setState(() {
              final radius = (_trackHeight - _handleHeight) / 2;
              _offsetY = (_offsetY + details.delta.dy).clamp(-radius, radius);
              final normalizedValue = _offsetY / radius; // -1.0 to 1.0 (Down is positive)
              widget.onChanged(normalizedValue);
            });
          },
          onPanEnd: (_) {
            setState(() {
              _offsetY = 0;
              widget.onChanged(0);
            });
          },
          onPanCancel: () {
            setState(() {
              _offsetY = 0;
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
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    7,
                    (index) => Container(
                      width: index == 3 ? 40 : 20,
                      height: 2,
                      color: index == 3 ? Colors.white24 : Colors.white10,
                    ),
                  ),
                ),
                // Forward/Backward Icons
                Positioned(
                  top: 20,
                  child: Opacity(
                    opacity: 0.3,
                    child: Icon(Icons.arrow_upward, color: Colors.white, size: 20),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  child: Opacity(
                    opacity: 0.3,
                    child: Icon(Icons.arrow_downward, color: Colors.white, size: 20),
                  ),
                ),
                // The Handle
                Transform.translate(
                  offset: Offset(0, _offsetY),
                  child: Container(
                    width: _trackWidth - 12,
                    height: _handleHeight,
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
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 30,
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 30,
                            height: 3,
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
