import 'package:drift/drift.dart';
import 'accounts_table.dart';
import 'categories_table.dart';
import 'recurring_transactions_table.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  RealColumn get amount => real()();
  RealColumn get taxAmount => real().withDefault(const Constant(0.0))();
  TextColumn get currencyCode => text().withDefault(const Constant('USD'))();
  TextColumn get type => text()(); // income, expense
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();
  IntColumn get recurringId =>
      integer().nullable().references(RecurringTransactions, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();
}
