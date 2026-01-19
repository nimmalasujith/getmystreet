import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class FoodTypeIcon extends StatelessWidget {
  final bool isVeg;
  final double size;

  const FoodTypeIcon({
    super.key,
    required this.isVeg,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isVeg ? Colors.green : Colors.red;
    final innerColor = isVeg ? Colors.green : Colors.red;
    final icon = isVeg ? Icons.circle : Icons.arrow_drop_up;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      alignment: Alignment.center,
      child: Transform.scale(
        // ✅ Apply zoom only for Non-Veg
        scale: isVeg ? 1.0 : 2.5,
        child: Icon(
          icon,
          color: innerColor,
          size: size * 0.7,
        ),
      ),
    );
  }
}