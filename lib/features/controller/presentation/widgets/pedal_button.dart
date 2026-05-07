import 'package:flutter/material.dart';

class PedalButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTapDown;
  final VoidCallback onTapUp;
  final double width;
  final double height;

  const PedalButton({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTapDown,
    required this.onTapUp,
    this.width = 80,
    this.height = 120,
  });

  @override
  State<PedalButton> createState() => _PedalButtonState();
}

class _PedalButtonState extends State<PedalButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        widget.onTapDown();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTapUp();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        widget.onTapUp();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: _isPressed ? widget.color.withOpacity(0.3) : Colors.grey[900],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: _isPressed ? widget.color : Colors.white10,
            width: 2,
          ),
          boxShadow: _isPressed
              ? [
                  BoxShadow(
                    color: widget.color.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _isPressed ? widget.color.withOpacity(0.2) : Colors.grey[850]!,
              _isPressed ? widget.color.withOpacity(0.4) : Colors.black,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              color: _isPressed ? widget.color : Colors.white38,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              widget.label,
              style: TextStyle(
                color: _isPressed ? widget.color : Colors.white38,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
