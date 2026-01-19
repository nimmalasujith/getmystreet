import 'package:flutter/material.dart';

class HighlightIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const HighlightIconButton({
    super.key,
    required this.icon,
    this.onPressed,
  });

  @override
  State<HighlightIconButton> createState() => _HighlightIconButtonState();
}

class _HighlightIconButtonState extends State<HighlightIconButton> {

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onPressed?.call();
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color:  Colors.grey.shade300,
            width: 1,
          ),

        ),
        child: Icon(
          widget.icon,
          color: Colors.black.withOpacity(0.7),
          size: 22,
        ),
      ),
    );
  }
}