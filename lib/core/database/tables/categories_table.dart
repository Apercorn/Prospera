import 'package:drift/drift.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get iconCode =>
      integer().withDefault(const Constant(0xe14f))(); // category
  IntColumn get colorValue =>
      integer().withDefault(const Constant(0xFF9E9E9E))();
  TextColumn get type => text()(); // income, expense
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
