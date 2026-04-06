import 'package:drift/drift.dart';

class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get counterpartyName => text().withLength(min: 1, max: 100)();
  RealColumn get totalAmount => real()();
  RealColumn get remainingAmount => real()();
  RealColumn get interestRate => real().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get direction => text()(); // owe, owed
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();
}
