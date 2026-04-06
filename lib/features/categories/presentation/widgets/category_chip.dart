import 'package:flutter/material.dart';

class CategoryChip extends StatelessWidget {
  final String name;
  final int colorValue;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({
    super.key,
    required this.name,
    required this.colorValue,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(name),
      selected: selected,
      selectedColor: Color(colorValue).withValues(alpha: 0.25),
      onSelected: onTap != null ? (_) => onTap!() : null,
    );
  }
}
