import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/calculator_numpad.dart';
import '../../../../shared/widgets/currency_picker.dart';

import '../../../accounts/presentation/providers/accounts_provider.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/transactions_provider.dart';

/// Full-screen fallback (used by GoRouter route).
class AddEditTransactionScreen extends StatefulWidget {
  final int? transactionId;

  const AddEditTransactionScreen({super.key, this.transactionId});

  @override
  State<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shown) {
      _shown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showAddTransactionSheet(context).then((_) {
          if (mounted) Navigator.of(context).pop();
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: IgnorePointer(child: SizedBox.expand()));
}

/// Shows the add-transaction bottom sheet. Can be called from anywhere.
Future<void> showAddTransactionSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _AddTransactionSheet(),
  );
}

class _AddTransactionSheet extends ConsumerStatefulWidget {
  const _AddTransactionSheet();

  @override
  ConsumerState<_AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<_AddTransactionSheet> {
  // State
  String _type = 'expense'; // expense, income
  double _amount = 0;
  String _currencyCode = 'USD';
  String _currencySymbol = '\$';
  int? _accountId;
  int? _categoryId;
  DateTime _date = DateTime.now();
  double _taxAmount = 0;
  bool _showTax = false;

  // UI state
  bool _saving = false;
  bool _showNumpad = true;

  // Controllers
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickCurrency() async {
    final result = await showCurrencyPicker(context);
    if (result != null) {
      setState(() {
        _currencyCode = result.code;
        _currencySymbol = result.symbolNative;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter an amount')));
      return;
    }
    if (_accountId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an account')));
      return;
    }

    setState(() => _saving = true);

    final companion = TransactionsCompanion.insert(
      accountId: _accountId!,
      categoryId: Value(_categoryId),
      amount: _amount,
      taxAmount: Value(_taxAmount),
      currencyCode: Value(_currencyCode),
      type: _type,
      name: Value(_nameController.text.trim()),
      note: Value(_noteController.text.trim()),
      date: _date,
    );

    await ref.read(addTransactionProvider)(companion);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final accountsAsync = ref.watch(allAccountsProvider);
    final categoriesAsync =
        _type == 'expense'
            ? ref.watch(expenseCategoriesProvider)
            : ref.watch(incomeCategoriesProvider);
    final taxPresets = ref.watch(taxPresetsProvider);
    final defaultTax = ref.watch(defaultTaxRateProvider);
    final namesAsync = ref.watch(transactionNamesProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        if (_showNumpad) {
          return _buildNumpadView(cs, tt);
        }
        return _buildDetailsView(
          cs,
          tt,
          scrollController,
          accountsAsync,
          categoriesAsync,
          taxPresets,
          defaultTax,
          namesAsync,
        );
      },
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // Step 1: Numpad for amount entry
  // ══════════════════════════════════════════════════════════════════

  Widget _buildNumpadView(ColorScheme cs, TextTheme tt) {
    return Column(
      children: [
        // ── Handle + type toggle ──
        _SheetHandle(cs: cs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'expense',
                label: Text('Expense'),
                icon: Icon(Icons.arrow_upward, size: 18),
              ),
              ButtonSegment(
                value: 'income',
                label: Text('Income'),
                icon: Icon(Icons.arrow_downward, size: 18),
              ),
            ],
            selected: {_type},
            onSelectionChanged:
                (s) => setState(() {
                  _type = s.first;
                  _categoryId = null;
                }),
          ),
        ),
        const SizedBox(height: 4),
        // ── Currency selector ──
        GestureDetector(
          onTap: _pickCurrency,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _currencyCode,
                  style: tt.bodySmall?.copyWith(color: cs.primary),
                ),
                Icon(Icons.arrow_drop_down, size: 16, color: cs.primary),
              ],
            ),
          ),
        ),
        // ── Numpad ──
        Expanded(
          child: CalculatorNumpad(
            initialValue: _amount,
            currencySymbol: _currencySymbol,
            onConfirm: (value) {
              setState(() {
                _amount = value;
                _showNumpad = false;
              });
            },
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════
  // Step 2: Transaction details
  // ══════════════════════════════════════════════════════════════════

  Widget _buildDetailsView(
    ColorScheme cs,
    TextTheme tt,
    ScrollController scrollController,
    AsyncValue<List<Account>> accountsAsync,
    AsyncValue<List<Category>> categoriesAsync,
    List<TaxPreset> taxPresets,
    double defaultTax,
    AsyncValue<List<String>> namesAsync,
  ) {
    return Column(
      children: [
        _SheetHandle(cs: cs),
        // ── Amount display (tappable to go back to numpad) ──
        GestureDetector(
          onTap: () => setState(() => _showNumpad = true),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$_currencySymbol ${_amount.toStringAsFixed(2)}',
                  style: tt.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        _type == 'expense'
                            ? const Color(0xFFEF5350)
                            : const Color(0xFF4CAF50),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.edit, size: 16, color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
        if (_showTax && _taxAmount > 0)
          Text(
            'Tax: $_currencySymbol ${_taxAmount.toStringAsFixed(2)}',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        const Divider(height: 16),

        // ── Scrollable details ──
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              // ── Account selector ──
              _DetailLabel('Account', cs: cs, tt: tt, required: true),
              const SizedBox(height: 6),
              accountsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
                data: (accounts) {
                  if (accounts.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Create an account first',
                          style: tt.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children:
                        accounts.map((a) {
                          final selected = _accountId == a.id;
                          return ChoiceChip(
                            avatar: Icon(
                              IconData(a.iconCode, fontFamily: 'MaterialIcons'),
                              size: 18,
                              color: Color(a.colorValue),
                            ),
                            label: Text(a.name),
                            selected: selected,
                            onSelected:
                                (_) => setState(() => _accountId = a.id),
                          );
                        }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16),

              // ── Category selector ──
              _DetailLabel('Category', cs: cs, tt: tt, required: false),
              const SizedBox(height: 6),
              categoriesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
                data: (categories) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      // Uncategorized option
                      ChoiceChip(
                        avatar: const Icon(
                          Icons.remove_circle_outline,
                          size: 18,
                        ),
                        label: const Text('None'),
                        selected: _categoryId == null,
                        onSelected:
                            (_) => setState(() {
                              _categoryId = null;
                            }),
                      ),
                      ...categories.map((c) {
                        final selected = _categoryId == c.id;
                        return ChoiceChip(
                          avatar: Icon(
                            IconData(c.iconCode, fontFamily: 'MaterialIcons'),
                            size: 18,
                            color: Color(c.colorValue),
                          ),
                          label: Text(c.name),
                          selected: selected,
                          onSelected:
                              (_) => setState(() {
                                _categoryId = c.id;
                              }),
                        );
                      }),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // ── Name (with autocomplete) ──
              _DetailLabel('Name', cs: cs, tt: tt, required: false),
              const SizedBox(height: 6),
              namesAsync.when(
                loading:
                    () => TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Starbucks, Supermarket',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                error:
                    (_, __) => TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Starbucks, Supermarket',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                data: (names) {
                  return Autocomplete<String>(
                    optionsBuilder: (textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable.empty();
                      }
                      return names.where(
                        (n) => n.toLowerCase().contains(
                          textEditingValue.text.toLowerCase(),
                        ),
                      );
                    },
                    onSelected: (v) => _nameController.text = v,
                    fieldViewBuilder: (
                      context,
                      controller,
                      focusNode,
                      onSubmit,
                    ) {
                      // Sync external controller
                      controller.addListener(
                        () => _nameController.text = controller.text,
                      );
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Starbucks, Supermarket',
                          helperText: 'Auto-fills from previous transactions',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // ── Note ──
              _DetailLabel('Note', cs: cs, tt: tt, required: false),
              const SizedBox(height: 6),
              TextField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Optional memo',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 16),

              // ── Date ──
              _DetailLabel('Date', cs: cs, tt: tt, required: false),
              const SizedBox(height: 6),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: cs.outline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 18, color: cs.primary),
                      const SizedBox(width: 10),
                      Text(
                        '${_date.day}/${_date.month}/${_date.year}',
                        style: tt.bodyLarge,
                      ),
                      const Spacer(),
                      if (_isToday)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Today',
                            style: tt.labelSmall?.copyWith(
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Tax ──
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _showTax = !_showTax),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.receipt_outlined,
                        size: 18,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text('Tax', style: tt.bodyMedium),
                      const Spacer(),
                      if (_taxAmount > 0)
                        Text(
                          '$_currencySymbol ${_taxAmount.toStringAsFixed(2)}',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      Icon(
                        _showTax
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showTax) ...[
                const SizedBox(height: 8),
                // Tax presets
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (defaultTax > 0)
                      ActionChip(
                        label: Text(
                          'Default ${defaultTax.toStringAsFixed(1)}%',
                        ),
                        onPressed:
                            () => setState(() {
                              _taxAmount = _amount * defaultTax / 100;
                            }),
                      ),
                    ...taxPresets.map(
                      (p) => ActionChip(
                        label: Text('${p.name} ${p.rate.toStringAsFixed(1)}%'),
                        onPressed:
                            () => setState(() {
                              _taxAmount = _amount * p.rate / 100;
                            }),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.calculate_outlined, size: 16),
                      label: const Text('Custom'),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          useRootNavigator: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder:
                              (_) => CalculatorNumpad(
                                initialValue: _taxAmount,
                                currencySymbol: _currencySymbol,
                                onConfirm: (v) {
                                  setState(() => _taxAmount = v);
                                  Navigator.of(
                                    context,
                                    rootNavigator: true,
                                  ).pop();
                                },
                              ),
                        );
                      },
                    ),
                    if (_taxAmount > 0)
                      ActionChip(
                        avatar: Icon(Icons.clear, size: 16, color: cs.error),
                        label: const Text('Clear'),
                        onPressed: () => setState(() => _taxAmount = 0),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),

        // ── Save button ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon:
                _saving
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.check),
            label: Text(
              _type == 'expense'
                  ? 'Add Expense  ·  $_currencySymbol ${(_amount + _taxAmount).toStringAsFixed(2)}'
                  : 'Add Income  ·  $_currencySymbol ${(_amount + _taxAmount).toStringAsFixed(2)}',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor:
                  _type == 'expense'
                      ? const Color(0xFFEF5350)
                      : const Color(0xFF4CAF50),
            ),
          ),
        ),
      ],
    );
  }

  bool get _isToday {
    final now = DateTime.now();
    return _date.year == now.year &&
        _date.month == now.month &&
        _date.day == now.day;
  }
}

class _SheetHandle extends StatelessWidget {
  final ColorScheme cs;
  const _SheetHandle({required this.cs});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: cs.onSurfaceVariant.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _DetailLabel extends StatelessWidget {
  final String label;
  final ColorScheme cs;
  final TextTheme tt;
  final bool required;

  const _DetailLabel(
    this.label, {
    required this.cs,
    required this.tt,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
        if (required)
          Text(' *', style: TextStyle(color: cs.error, fontSize: 14)),
      ],
    );
  }
}
