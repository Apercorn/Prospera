import 'package:drift/drift.dart';

class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get type => text()(); // checking, savings
  TextColumn get description => text().withDefault(const Constant(''))();
  RealColumn get balance => real().withDefault(const Constant(0.0))();
  TextColumn get currencyCode => text().withDefault(const Constant('USD'))();
  IntColumn get colorValue =>
      integer().withDefault(const Constant(0xFF009688))();
  IntColumn get iconCode =>
      integer().withDefault(const Constant(0xe25a))(); // account_balance
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();
}
