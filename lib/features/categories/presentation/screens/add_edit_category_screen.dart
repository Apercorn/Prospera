import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/icon_color_picker.dart';
import '../providers/categories_provider.dart';

class AddEditCategoryScreen extends ConsumerStatefulWidget {
  final int? categoryId;

  const AddEditCategoryScreen({super.key, this.categoryId});

  @override
  ConsumerState<AddEditCategoryScreen> createState() =>
      _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends ConsumerState<AddEditCategoryScreen> {
  final _nameController = TextEditingController();
  String _type = 'expense'; // expense or income
  int _iconCode = 0xe14f; // Icons.category
  int _colorValue = 0xFF9E9E9E;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a category name')),
      );
      return;
    }

    setState(() => _saving = true);

    final companion = CategoriesCompanion.insert(
      name: name,
      type: _type,
      iconCode: Value(_iconCode),
      colorValue: Value(_colorValue),
      isDefault: const Value(false),
    );

    await ref.read(addCategoryProvider)(companion);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Category'),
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
              labelText: 'Category Name',
              hintText: 'e.g. Groceries',
              helperText: 'A short name for this spending or income category',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          // ── Type toggle ─────────────────────────────────────────
          Text(
            'Type',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'expense',
                label: Text('Expense'),
                icon: Icon(Icons.arrow_upward),
              ),
              ButtonSegment(
                value: 'income',
                label: Text('Income'),
                icon: Icon(Icons.arrow_downward),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 20),

          // ── Icon picker ─────────────────────────────────────────
          Text(
            'Icon',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final icon = await showIconPicker(context);
              if (icon != null) setState(() => _iconCode = icon.codePoint);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                  const SizedBox(width: 12),
                  const Text('Tap to change icon'),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Color picker ────────────────────────────────────────
          Text(
            'Color',
            style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final color = await showColorPicker(context);
              if (color != null) setState(() => _colorValue = color.toARGB32());
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 14, backgroundColor: Color(_colorValue)),
                  const SizedBox(width: 12),
                  const Text('Tap to change color'),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
