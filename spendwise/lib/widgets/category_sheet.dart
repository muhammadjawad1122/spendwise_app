import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/category_chip.dart';
import '../widgets/primary_button.dart';

const _palette = [
  '#FF6384', '#36A2EB', '#FFCE56', '#4BC0C0', '#9966FF', '#FF9F40',
  '#4CAF50', '#00BCD4', '#E91E63', '#795548', '#607D8B', '#F44336',
];

/// Bottom sheet to add a category, or edit one when [existing] is given.
Future<void> showCategorySheet(BuildContext context,
    {SpendCategory? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
      child: _CategorySheet(existing: existing),
    ),
  );
}

class _CategorySheet extends StatefulWidget {
  const _CategorySheet({this.existing});
  final SpendCategory? existing;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late final TextEditingController _name;
  late bool _isIncome;
  late String _colorHex;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _isIncome = e?.isIncome ?? false;
    _colorHex = (e != null && e.colorHex.isNotEmpty) ? e.colorHex : _palette[1];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter a name');
      return;
    }
    if (name.length > 30) {
      setState(() => _error = 'Name can be at most 30 characters');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final provider = context.read<CategoryProvider>();
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = widget.existing == null
        ? await provider.create(
            name: name, isIncome: _isIncome, colorHex: _colorHex)
        : await provider.update(widget.existing!.id,
            name: name, colorHex: _colorHex);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error; // shown inside the sheet, a snackbar would be hidden
      });
      return;
    }
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(content: Text('Category saved')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      if (!_palette.contains(_colorHex)) _colorHex,
      ..._palette,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.existing == null ? 'New category' : 'Edit category',
              style: AppText.heading),
          if (widget.existing == null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                CategoryChip(
                  label: 'Expense',
                  selected: !_isIncome,
                  onTap: () => setState(() => _isIncome = false),
                ),
                const SizedBox(width: 8),
                CategoryChip(
                  label: 'Income',
                  selected: _isIncome,
                  onTap: () => setState(() => _isIncome = true),
                ),
              ],
            ),
          ],
          AppTextField(
            label: 'Name',
            controller: _name,
            hint: 'e.g. Gym, Gifts, Pocket money',
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 16, bottom: 8),
            child: Text('Color', style: AppText.label),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: colors.map((hex) {
              final selected = hex == _colorHex;
              return GestureDetector(
                onTap: () => setState(() => _colorHex = hex),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colorFromHex(hex),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? AppColors.ink : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              );
            }).toList(),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!,
                  style: const TextStyle(
                      color: AppColors.expense, fontSize: 13)),
            ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Save', loading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
