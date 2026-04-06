import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/calculator_numpad.dart';
import '../../../../shared/widgets/currency_picker.dart';
import '../../../../shared/widgets/icon_color_picker.dart';
import '../providers/accounts_provider.dart';

class AddEditAccountScreen extends ConsumerStatefulWidget {
  final int? accountId;

  const AddEditAccountScreen({super.key, this.accountId});

  @override
  ConsumerState<AddEditAccountScreen> createState() =>
      _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends ConsumerState<AddEditAccountScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _type = 'checking';
  String _currencyCode = 'USD';
  String _currencySymbol = '\$';
  double _balance = 0;
  int _iconCode = 0xe25a; // account_balance
  int _colorValue = 0xFF009688;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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

  void _pickBalance() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: CalculatorNumpad(
              initialValue: _balance,
              currencySymbol: _currencySymbol,
              onConfirm: (value) {
                setState(() => _balance = value);
                Navigator.pop(context);
              },
            ),
          ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an account name')),
      );
      return;
    }

    setState(() => _saving = true);

    final companion = AccountsCompanion.insert(
      name: name,
      type: _type,
      description: Value(_descriptionController.text.trim()),
      balance: Value(_balance),
      currencyCode: Value(_currencyCode),
      colorValue: Value(_colorValue),
      iconCode: Value(_iconCode),
    );

    await ref.read(addAccountProvider)(companion);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Account'),
        actions: [
          FilledButton(
            onPressed: _saving ? null : _save,
            child:
                _saving
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Text('Save'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Preview ─────────────────────────────────────────────
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Color(_colorValue).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                IconData(_iconCode, fontFamily: 'MaterialIcons'),
                color: Color(_colorValue),
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Name ────────────────────────────────────────────────
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Account Name',
              hintText: 'e.g. Main Checking',
              helperText: 'Give your account a memorable name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // ── Description ─────────────────────────────────────────
          TextField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Short Description',
              hintText: 'e.g. Daily spending account',
              helperText: 'Optional brief note about this account',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          // ── Type ────────────────────────────────────────────────
          Text(
            'Account Type',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose how this account is used',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'checking',
                label: Text('Checking'),
                icon: Icon(Icons.account_balance),
              ),
              ButtonSegment(
                value: 'savings',
                label: Text('Savings'),
                icon: Icon(Icons.savings),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 20),

          // ── Currency ────────────────────────────────────────────
          Text(
            'Currency',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'The currency this account uses',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickCurrency,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: cs.primaryContainer,
                    child: Text(
                      _currencySymbol,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(_currencyCode, style: tt.bodyLarge),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Balance ─────────────────────────────────────────────
          Text(
            'Starting Balance',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'Current balance of this account',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickBalance,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.calculate_outlined, color: cs.primary),
                  const SizedBox(width: 12),
                  Text(
                    '$_currencySymbol ${_balance.toStringAsFixed(2)}',
                    style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Icon & Color ────────────────────────────────────────
          Text(
            'Appearance',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose an icon and color for quick identification',
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final icon = await showIconPicker(context);
                    if (icon != null) {
                      setState(() => _iconCode = icon.codePoint);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: cs.outline),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          IconData(_iconCode, fontFamily: 'MaterialIcons'),
                          color: Color(_colorValue),
                        ),
                        const SizedBox(width: 8),
                        const Text('Icon'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final color = await showColorPicker(context);
                    if (color != null) {
                      setState(() => _colorValue = color.toARGB32());
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: cs.outline),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(_colorValue),
                        ),
                        const SizedBox(width: 8),
                        const Text('Color'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // ── Submit ───────────────────────────────────────────────
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon:
                _saving
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.check),
            label: const Text('Create Account'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
