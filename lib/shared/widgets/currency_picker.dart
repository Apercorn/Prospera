import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Data model for a single currency entry.
class CurrencyInfo {
  final String code;
  final String name;
  final String symbol;
  final String symbolNative;
  final int decimalDigits;

  const CurrencyInfo({
    required this.code,
    required this.name,
    required this.symbol,
    required this.symbolNative,
    required this.decimalDigits,
  });
}

/// Opens a draggable bottom sheet with a searchable list of currencies.
/// Returns the selected [CurrencyInfo] or null if dismissed.
Future<CurrencyInfo?> showCurrencyPicker(BuildContext context) {
  return showModalBottomSheet<CurrencyInfo>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _CurrencyPickerSheet(),
  );
}

class _CurrencyPickerSheet extends StatefulWidget {
  const _CurrencyPickerSheet();

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  List<CurrencyInfo> _currencies = [];
  List<CurrencyInfo> _filtered = [];
  final _searchController = TextEditingController();
  bool _loading = true;

  // Popular currencies pinned at top when no search
  static const _popular = [
    'USD',
    'EUR',
    'GBP',
    'CAD',
    'AUD',
    'JPY',
    'INR',
    'CNY',
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrencies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrencies() async {
    final jsonStr = await rootBundle.loadString('lib/data/currency.json');
    final Map<String, dynamic> data = json.decode(jsonStr);
    final list = <CurrencyInfo>[];

    for (final entry in data.entries) {
      final m = entry.value as Map<String, dynamic>;
      list.add(
        CurrencyInfo(
          code: m['code'] as String? ?? entry.key,
          name: m['name'] as String? ?? '',
          symbol: m['symbol'] as String? ?? entry.key,
          symbolNative: m['symbol_native'] as String? ?? entry.key,
          decimalDigits: (m['decimal_digits'] as num?)?.toInt() ?? 2,
        ),
      );
    }

    list.sort((a, b) => a.code.compareTo(b.code));
    setState(() {
      _currencies = list;
      _filtered = list;
      _loading = false;
    });
  }

  void _onSearch(String query) {
    final q = query.toLowerCase().trim();
    setState(() {
      if (q.isEmpty) {
        _filtered = _currencies;
      } else {
        _filtered =
            _currencies
                .where(
                  (c) =>
                      c.code.toLowerCase().contains(q) ||
                      c.name.toLowerCase().contains(q) ||
                      c.symbol.toLowerCase().contains(q),
                )
                .toList();
      }
    });
  }

  List<CurrencyInfo> get _orderedList {
    if (_searchController.text.isNotEmpty) return _filtered;
    // Put popular currencies first
    final popular = <CurrencyInfo>[];
    final rest = <CurrencyInfo>[];
    for (final c in _filtered) {
      if (_popular.contains(c.code)) {
        popular.add(c);
      } else {
        rest.add(c);
      }
    }
    popular.sort(
      (a, b) => _popular.indexOf(a.code).compareTo(_popular.indexOf(b.code)),
    );
    return [...popular, ...rest];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final list = _orderedList;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder:
          (context, scrollController) => Column(
            children: [
              // ── Handle ──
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  'Select Currency',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // ── Search ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Search currency...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: cs.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 16,
                    ),
                  ),
                ),
              ),
              // ── List ──
              Expanded(
                child:
                    _loading
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.builder(
                          controller: scrollController,
                          itemCount: list.length,
                          itemBuilder: (context, i) {
                            final c = list[i];
                            final isPop =
                                _popular.contains(c.code) &&
                                _searchController.text.isEmpty;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    isPop
                                        ? cs.primaryContainer
                                        : cs.surfaceContainerHigh,
                                child: Text(
                                  c.symbolNative,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        isPop
                                            ? cs.onPrimaryContainer
                                            : cs.onSurface,
                                  ),
                                ),
                              ),
                              title: Text(c.code),
                              subtitle: Text(
                                c.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                c.symbol,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              onTap: () => Navigator.pop(context, c),
                            );
                          },
                        ),
              ),
            ],
          ),
    );
  }
}
