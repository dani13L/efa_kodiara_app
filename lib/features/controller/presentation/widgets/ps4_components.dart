import 'package:flutter/material.dart';

class DPad extends StatelessWidget {
  final Function(double x, double y)? onDirectionChanged;

  const DPad({super.key, this.onDirectionChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Up
          Align(
            alignment: Alignment.topCenter,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_up,
              onTapDown: () => onDirectionChanged?.call(0, -1),
              onTapUp: () => onDirectionChanged?.call(0, 0),
            ),
          ),
          // Down
          Align(
            alignment: Alignment.bottomCenter,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_down,
              onTapDown: () => onDirectionChanged?.call(0, 1),
              onTapUp: () => onDirectionChanged?.call(0, 0),
            ),
          ),
          // Left
          Align(
            alignment: Alignment.centerLeft,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_left,
              onTapDown: () => onDirectionChanged?.call(-1, 0),
              onTapUp: () => onDirectionChanged?.call(0, 0),
            ),
          ),
          // Right
          Align(
            alignment: Alignment.centerRight,
            child: _DpadButton(
              icon: Icons.keyboard_arrow_right,
              onTapDown: () => onDirectionChanged?.call(1, 0),
              onTapUp: () => onDirectionChanged?.call(0, 0),
            ),
          ),
        ],
      ),
    );
  }
}

class _DpadButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTapDown;
  final VoidCallback onTapUp;

  const _DpadButton({
    required this.icon,
    required this.onTapDown,
    required this.onTapUp,
  });

  @override
  State<_DpadButton> createState() => _DpadButtonState();
}

class _DpadButtonState extends State<_DpadButton> {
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
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: _isPressed ? Colors.grey[800] : Colors.grey[900],
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: _isPressed ? Colors.white : Colors.white10),
          boxShadow: _isPressed ? [BoxShadow(color: Colors.white10, blurRadius: 10)] : [],
        ),
        child: Icon(widget.icon, color: _isPressed ? Colors.white : Colors.white54, size: 20),
      ),
    );
  }
}

class ActionButtons extends StatelessWidget {
  final Function(double x, double y)? onDirectionChanged;
  const ActionButtons({super.key, this.onDirectionChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        children: [
          // Triangle (Top)
          Align(
            alignment: Alignment.topCenter,
            child: _ActionButton(
              onTapDown: () => onDirectionChanged?.call(0, -1),
              onTapUp: () => onDirectionChanged?.call(0, 0),
              child: Icon(Icons.change_history, color: Colors.white38, size: 18),
            ),
          ),
          // Cross (Bottom)
          Align(
            alignment: Alignment.bottomCenter,
            child: _ActionButton(
              onTapDown: () => onDirectionChanged?.call(0, 1),
              onTapUp: () => onDirectionChanged?.call(0, 0),
              highlight: true,
              child: Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ),
          // Square (Left)
          Align(
            alignment: Alignment.centerLeft,
            child: _ActionButton(
              onTapDown: () => onDirectionChanged?.call(-1, 0),
              onTapUp: () => onDirectionChanged?.call(0, 0),
              child: Container(width: 14, height: 14, decoration: BoxDecoration(border: Border.all(color: Colors.white38, width: 2))),
            ),
          ),
          // Circle (Right)
          Align(
            alignment: Alignment.centerRight,
            child: _ActionButton(
              onTapDown: () => onDirectionChanged?.call(1, 0),
              onTapUp: () => onDirectionChanged?.call(0, 0),
              child: Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white38, width: 2))),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final Widget child;
  final bool highlight;
  final VoidCallback onTapDown;
  final VoidCallback onTapUp;

  const _ActionButton({
    required this.child,
    this.highlight = false,
    required this.onTapDown,
    required this.onTapUp,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = widget.highlight || _isPressed;
    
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
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isHighlighted ? Colors.grey[800] : Colors.grey[900],
          shape: BoxShape.circle,
          border: Border.all(color: isHighlighted ? Colors.white : Colors.white10),
          boxShadow: isHighlighted ? [BoxShadow(color: Colors.white10, blurRadius: 10)] : [],
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}
