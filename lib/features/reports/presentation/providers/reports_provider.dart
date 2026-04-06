import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/reports_repository.dart';
import '../../domain/report_period.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  return ReportsRepository();
});

final selectedPeriodProvider =
    NotifierProvider<SelectedPeriodNotifier, ReportPeriod>(
      SelectedPeriodNotifier.new,
    );

class SelectedPeriodNotifier extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() => ReportPeriod.month;

  void select(ReportPeriod period) => state = period;
}

// TODO: Add async providers for report data
