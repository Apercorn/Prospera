import 'package:flutter/material.dart';
import '../../../../shared/widgets/category_icon.dart';

class CategoryListTile extends StatelessWidget {
  final String name;
  final int iconCode;
  final int colorValue;
  final String typeName;
  final VoidCallback? onTap;

  const CategoryListTile({
    super.key,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    required this.typeName,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CategoryIcon(iconCode: iconCode, colorValue: colorValue),
      title: Text(name),
      subtitle: Text(typeName),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
