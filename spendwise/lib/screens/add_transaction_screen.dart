import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/auth_provider.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/money.dart';
import '../utils/snack.dart';
import '../widgets/app_text_field.dart';
import '../widgets/category_chip.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_header.dart';

/// Add a new transaction, or edit one when [existing] is given.
class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key, this.existing});
  final TransactionItem? existing;

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late bool _isIncome;
  SpendCategory? _category;
  late DateTime _date;
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final TextEditingController _dateText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _isIncome = e?.isIncome ?? false;
    _category = e?.category;
    _date = e?.date ?? DateTime.now();
    _amount = TextEditingController(
        text: e == null
            ? ''
            : (e.amount == e.amount.roundToDouble()
                ? e.amount.round().toString()
                : e.amount.toString()));
    _note = TextEditingController(text: e?.note ?? '');
    _dateText = TextEditingController(text: formatDate(_date));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateText.text = formatDate(picked);
      });
    }
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.replaceAll(',', '').trim());
    if (amount == null || amount <= 0) {
      showSnack(context, 'Please enter an amount greater than 0');
      return;
    }
    if (_note.text.trim().length > 200) {
      showSnack(context, 'The note can be at most 200 characters');
      return;
    }
    final options = context.read<CategoryProvider>().byType(_isIncome);
    final categoryId =
        _category?.id ?? (options.isNotEmpty ? options.first.id : null);
    if (categoryId == null) {
      showSnack(context, 'Please choose a category');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await context.read<TransactionProvider>().save(
          id: widget.existing?.id,
          amount: amount,
          categoryId: categoryId,
          date: _date,
          note: _note.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      showSnack(context, error);
      return;
    }
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(content: Text('Transaction saved')));
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text('"${existing.title}" will be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete',
                  style: TextStyle(color: AppColors.expense))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final error = await context.read<TransactionProvider>().delete(existing);
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      showSnack(context, error);
      return;
    }
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger
        .showSnackBar(const SnackBar(content: Text('Transaction deleted')));
  }

  Widget _typeButton(String label, bool income) {
    final selected = _isIncome == income;
    final color = income ? AppColors.income : AppColors.expense;
    final tint = income ? AppColors.incomeTint : AppColors.expenseTint;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          if (_isIncome != income) {
            _isIncome = income;
            _category = null; // pick again from the other list
          }
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? tint : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(color: selected ? color : AppColors.line),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? color : AppColors.muted)),
        ),
      ),
    );
  }

  Widget _categories() {
    final cats = context.watch<CategoryProvider>();
    if (cats.loading && cats.all.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (cats.error != null && cats.all.isEmpty) {
      return Row(
        children: [
          Expanded(child: Text(cats.error!, style: AppText.small)),
          TextButton(onPressed: cats.load, child: const Text('Retry')),
        ],
      );
    }
    final options = cats.byType(_isIncome);
    final selectedId =
        _category?.id ?? (options.isNotEmpty ? options.first.id : null);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options
          .map((c) => CategoryChip(
                label: c.name,
                emoji: c.emoji,
                selected: selectedId == c.id,
                onTap: () => setState(() => _category = c),
              ))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.select<AuthProvider, String>((a) => a.user?.currency ?? 'PKR'); // rebuild on currency change
    const amountStyle = TextStyle(
        fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.teal);

    return Scaffold(
      body: Column(
        children: [
          ScreenHeader(
            title: widget.existing == null
                ? 'Add transaction'
                : 'Edit transaction',
            showBack: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _typeButton('Income', true),
                      const SizedBox(width: 10),
                      _typeButton('Expense', false),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      children: [
                        const Text('Amount', style: AppText.label),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${Money.symbol} ', style: amountStyle),
                            SizedBox(
                              width: 150,
                              child: TextField(
                                controller: _amount,
                                keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true),
                                style: amountStyle,
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  hintText: '0',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 16, bottom: 8),
                    child: Text('Category', style: AppText.label),
                  ),
                  _categories(),
                  AppTextField(
                    label: 'Date',
                    controller: _dateText,
                    readOnly: true,
                    onTap: _pickDate,
                    trailing: const Icon(Icons.calendar_today_outlined,
                        size: 20, color: AppColors.muted),
                  ),
                  AppTextField(label: 'Note (optional)', controller: _note),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Save transaction',
                    loading: _saving,
                    onPressed: _save,
                  ),
                  if (widget.existing != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton(
                        onPressed: _saving ? null : _delete,
                        child: const Text('Delete transaction',
                            style: TextStyle(
                                color: AppColors.expense,
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
