import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_routes.dart';

class AppScaffold extends StatefulWidget {
  final Widget child;
  const AppScaffold({super.key, required this.child});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  static const _tabs = [
    (
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    (
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Transactions',
    ),
    (
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
      label: 'Accounts',
    ),
    (
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart,
      label: 'Reports',
    ),
  ];

  static const _tabRoutes = [
    AppRoutes.dashboard,
    AppRoutes.transactions,
    AppRoutes.accounts,
    AppRoutes.reports,
  ];

  int _lastIndex = 0;
  bool _goingRight = true;

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    for (int i = _tabRoutes.length - 1; i >= 0; i--) {
      if (location.startsWith(_tabRoutes[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _currentIndex(context);

    // Track direction for slide — works for taps AND back-button pops
    if (index != _lastIndex) {
      _goingRight = index > _lastIndex;
      _lastIndex = index;
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey(index);
          final offset = Tween<Offset>(
            begin: Offset(
              isIncoming ? (_goingRight ? 1 : -1) : (_goingRight ? -1 : 1),
              0,
            ),
            end: Offset.zero,
          );
          return SlideTransition(
            position: offset.animate(animation),
            child: child,
          );
        },
        child: KeyedSubtree(key: ValueKey(index), child: widget.child),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_tabRoutes[i]),
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
              enabled: true,
            ),
        ],
      ),
    );
  }
}
