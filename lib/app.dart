import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/providers/theme_provider.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

class ProsperaApp extends ConsumerWidget {
  const ProsperaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seedColor = ref.watch(seedColorProvider);
    final themeModeIndex = ref.watch(themeModeProvider);
    final amoled = ref.watch(amoledProvider);

    final themeMode = switch (themeModeIndex) {
      1 => ThemeMode.light,
      2 => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return MaterialApp.router(
      title: 'Prospera',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seedColor: seedColor),
      darkTheme:
          amoled
              ? AppTheme.amoled(seedColor: seedColor)
              : AppTheme.dark(seedColor: seedColor),
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
