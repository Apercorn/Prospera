import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ThemeColorPicker extends StatelessWidget {
  final Color selected;
  final ValueChanged<Color> onColorSelected;

  const ThemeColorPicker({
    super.key,
    required this.selected,
    required this.onColorSelected,
  });

  static const _presets = [
    AppColors.defaultSeed,
    Colors.blue,
    Colors.indigo,
    Colors.deepPurple,
    Colors.pink,
    Colors.red,
    Colors.orange,
    Colors.amber,
    Colors.green,
    Colors.cyan,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final color in _presets)
          GestureDetector(
            onTap: () => onColorSelected(color),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border:
                    selected.toARGB32() == color.toARGB32()
                        ? Border.all(
                          color: Theme.of(context).colorScheme.onSurface,
                          width: 3,
                        )
                        : null,
              ),
              child:
                  selected.toARGB32() == color.toARGB32()
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
            ),
          ),
      ],
    );
  }
}
