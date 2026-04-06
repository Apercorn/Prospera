import 'package:flutter/material.dart';

/// A curated set of icons for accounts and categories.
const List<IconData> kAvailableIcons = [
  // Finance
  Icons.account_balance,
  Icons.account_balance_wallet,
  Icons.savings,
  Icons.credit_card,
  Icons.payments,
  Icons.attach_money,
  Icons.monetization_on,
  Icons.currency_exchange,
  Icons.receipt_long,
  Icons.request_quote,

  // Shopping & Food
  Icons.restaurant,
  Icons.local_cafe,
  Icons.local_grocery_store,
  Icons.shopping_bag,
  Icons.shopping_cart,
  Icons.store,
  Icons.local_mall,
  Icons.local_bar,

  // Transport
  Icons.directions_car,
  Icons.directions_bus,
  Icons.flight,
  Icons.directions_bike,
  Icons.train,
  Icons.local_taxi,
  Icons.local_gas_station,
  Icons.two_wheeler,

  // Home & Utilities
  Icons.home,
  Icons.apartment,
  Icons.electrical_services,
  Icons.water_drop,
  Icons.wifi,
  Icons.phone_android,
  Icons.tv,
  Icons.build,

  // Health & Education
  Icons.local_hospital,
  Icons.medical_services,
  Icons.fitness_center,
  Icons.spa,
  Icons.school,
  Icons.menu_book,
  Icons.science,
  Icons.psychology,

  // Entertainment & Lifestyle
  Icons.movie,
  Icons.music_note,
  Icons.sports_esports,
  Icons.sports_basketball,
  Icons.sports_soccer,
  Icons.sports_tennis,
  Icons.theater_comedy,
  Icons.celebration,

  // Personal
  Icons.checkroom,
  Icons.dry_cleaning,
  Icons.self_improvement,
  Icons.child_care,
  Icons.pets,
  Icons.face,
  Icons.diamond,
  Icons.redeem,

  // Work
  Icons.work,
  Icons.business_center,
  Icons.laptop_mac,
  Icons.code,
  Icons.trending_up,
  Icons.bar_chart,
  Icons.analytics,
  Icons.engineering,

  // Other
  Icons.favorite,
  Icons.star,
  Icons.lightbulb,
  Icons.palette,
  Icons.camera_alt,
  Icons.travel_explore,
  Icons.public,
  Icons.more_horiz,
];

/// A curated set of colors for accounts and categories.
const List<Color> kAvailableColors = [
  Color(0xFFEF5350), // Red
  Color(0xFFEC407A), // Pink
  Color(0xFFAB47BC), // Purple
  Color(0xFF7E57C2), // Deep Purple
  Color(0xFF5C6BC0), // Indigo
  Color(0xFF42A5F5), // Blue
  Color(0xFF29B6F6), // Light Blue
  Color(0xFF26C6DA), // Cyan
  Color(0xFF26A69A), // Teal
  Color(0xFF66BB6A), // Green
  Color(0xFF9CCC65), // Light Green
  Color(0xFFD4E157), // Lime
  Color(0xFFFFEE58), // Yellow
  Color(0xFFFFA726), // Orange
  Color(0xFFFF7043), // Deep Orange
  Color(0xFF8D6E63), // Brown
  Color(0xFF78909C), // Blue Grey
  Color(0xFF607D8B), // Blue Grey darker
];

/// Opens a bottom sheet for picking an icon. Returns the selected icon's
/// codePoint or null.
Future<IconData?> showIconPicker(BuildContext context) {
  return showModalBottomSheet<IconData>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      return DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder:
            (context, scrollController) => Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Choose Icon',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemCount: kAvailableIcons.length,
                    itemBuilder: (context, i) {
                      final icon = kAvailableIcons[i];
                      return Material(
                        color: cs.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.pop(context, icon),
                          child: Icon(icon, size: 24, color: cs.onSurface),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      );
    },
  );
}

/// Opens a bottom sheet for picking a color. Returns the selected Color or null.
Future<Color?> showColorPicker(BuildContext context) {
  return showModalBottomSheet<Color>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Choose Color',
              style: Theme.of(
                ctx,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children:
                  kAvailableColors.map((color) {
                    return GestureDetector(
                      onTap: () => Navigator.pop(ctx, color),
                      child: CircleAvatar(radius: 22, backgroundColor: color),
                    );
                  }).toList(),
            ),
          ],
        ),
      );
    },
  );
}
