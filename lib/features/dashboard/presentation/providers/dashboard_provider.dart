import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/dashboard_summary.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  // TODO: Compute from real data
  return DashboardSummary.empty;
});
