import 'package:flutter/material.dart';

class CategoryIcon extends StatelessWidget {
  final int iconCode;
  final int colorValue;
  final double size;

  const CategoryIcon({
    super.key,
    required this.iconCode,
    required this.colorValue,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Color(colorValue).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(
        IconData(iconCode, fontFamily: 'MaterialIcons'),
        color: Color(colorValue),
        size: size * 0.55,
      ),
    );
  }
}
