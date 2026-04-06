class CategoryEntity {
  final int id;
  final String name;
  final int iconCode;
  final int colorValue;
  final String type; // income, expense
  final bool isDefault;
  final DateTime createdAt;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    required this.type,
    this.isDefault = false,
    required this.createdAt,
  });
}
