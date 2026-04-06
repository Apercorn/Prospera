import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_routes.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/settings_widgets.dart';
import '../widgets/theme_color_picker.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final seedColor = ref.watch(seedColorProvider);
    final amoled = ref.watch(amoledProvider);

    final modeLabels = ['System', 'Light', 'Dark'];
    final modeIcons = [
      Icons.brightness_auto_outlined,
      Icons.light_mode_outlined,
      Icons.dark_mode_outlined,
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(title: const Text('Settings')),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 32),
            sliver: SliverList.list(
              children: [
                // ── Appearance ───────────────────────────────────────────────
                const SettingsSectionHeader(title: 'Appearance'),
                SettingsGroup(
                  children: [
                    SettingsItem(
                      icon: Icons.palette_outlined,
                      title: 'Theme Color',
                      subtitle: 'Customize your accent color',
                      trailing: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: seedColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      onTap: () => _showColorPicker(context, ref, seedColor),
                    ),
                    SettingsItem(
                      icon: modeIcons[themeMode],
                      title: 'Appearance',
                      subtitle: modeLabels[themeMode],
                      onTap:
                          () => _showAppearancePicker(
                            context,
                            ref,
                            themeMode,
                            modeLabels,
                            modeIcons,
                          ),
                    ),
                    if (themeMode == 2)
                      SettingsSwitchItem(
                        icon: Icons.nightlight_outlined,
                        title: 'AMOLED Dark',
                        subtitle: 'Pure black background',
                        value: amoled,
                        onChanged:
                            (_) => ref.read(amoledProvider.notifier).toggle(),
                        showDivider: false,
                      ),
                  ],
                ),

                // ── Data ─────────────────────────────────────────────────────
                const SettingsSectionHeader(title: 'Data'),
                SettingsGroup(
                  children: [
                    SettingsItem(
                      icon: Icons.category_outlined,
                      title: 'Categories',
                      subtitle: 'Manage income & expense categories',
                      showDivider: false,
                      onTap: () => context.push(AppRoutes.categories),
                    ),
                  ],
                ),

                // ── Sync ─────────────────────────────────────────────────────
                const SettingsSectionHeader(title: 'Cloud'),
                SettingsGroup(
                  children: [
                    SettingsItem(
                      icon: Icons.cloud_outlined,
                      title: 'Cloud Sync',
                      subtitle: 'Sign in to sync across devices',
                      showDivider: false,
                      onTap: () {
                        // TODO: navigate to auth / show sync status
                      },
                    ),
                  ],
                ),

                // ── About ────────────────────────────────────────────────────
                const SettingsSectionHeader(title: 'About'),
                SettingsGroup(
                  children: [
                    SettingsItem(
                      icon: Icons.info_outlined,
                      title: 'Version',
                      subtitle: '1.0.0',
                      showDivider: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────

  void _showColorPicker(BuildContext context, WidgetRef ref, Color current) {
    showModalBottomSheet<void>(
      context: context,
      builder:
          (ctx) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(ctx).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text('Theme Color', style: Theme.of(ctx).textTheme.titleMedium),
                
                const SizedBox(height: 16),

                ThemeColorPicker(
                  selected: current,
                  onColorSelected: (color) {
                    ref.read(seedColorProvider.notifier).setColor(color);
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );
  }

  void _showAppearancePicker(
    BuildContext context,
    WidgetRef ref,
    int current,
    List<String> labels,
    List<IconData> icons,
  ) {
    showDialog<void>(
      context: context,
      builder:
          (ctx) => SimpleDialog(
            title: const Text('Appearance'),
            children: [
              for (int i = 0; i < labels.length; i++)
                SimpleDialogOption(
                  onPressed: () {
                    ref.read(themeModeProvider.notifier).setMode(i);
                    Navigator.of(ctx).pop();
                  },
                  child: Row(
                    children: [
                      Icon(
                        icons[i],
                        color:
                            i == current
                                ? Theme.of(ctx).colorScheme.primary
                                : null,
                      ),

                      const SizedBox(width: 12),

                      Text(
                        labels[i],
                        style: TextStyle(
                          color:
                              i == current
                                  ? Theme.of(ctx).colorScheme.primary
                                  : null,
                          fontWeight:
                              i == current
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                        ),
                      ),

                      if (i == current) ...[
                        const Spacer(),
                        Icon(
                          Icons.check,
                          size: 18,
                          color: Theme.of(ctx).colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
    );
  }
}
