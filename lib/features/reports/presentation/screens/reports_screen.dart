import 'package:flutter/material.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: const Text('Reports')),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bar_chart_outlined, size: 64),
                  SizedBox(height: 16),
                  Text('Reports & analytics will appear here'),
                  // TODO: PeriodSelector
                  // TODO: SpendingByCategoryChart
                  // TODO: IncomeVsExpenseChart
                  // TODO: MonthlyTrendChart
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
