import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/auth_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/snack.dart';
import '../widgets/category_chip.dart';
import '../widgets/screen_header.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    // wait until the user stops typing before asking the server
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) context.read<TransactionProvider>().setSearch(value);
    });
  }

  void _edit(TransactionItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddTransactionScreen(existing: item)),
    );
  }

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _list(TransactionProvider tx) {
    if (tx.loading && tx.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (tx.error != null && tx.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tx.error!,
                  textAlign: TextAlign.center, style: AppText.small),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: tx.load, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    final now = DateTime.now();
    final children = <Widget>[];
    String? lastLabel;
    for (final t in tx.items) {
      final label = dayLabel(t.date, now);
      if (label != lastLabel) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted)),
        ));
        lastLabel = label;
      }
      children.add(Dismissible(
        key: ValueKey(t.id),
        direction: DismissDirection.endToStart,
        background: Container(
          color: AppColors.expense,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        onDismissed: (_) async {
          final error = await tx.delete(t);
          if (mounted) showSnack(context, error ?? '${t.title} deleted');
        },
        child: Container(
          color: Colors.white,
          child: TransactionTile(item: t, onTap: () => _edit(t)),
        ),
      ));
    }

    if (tx.items.isEmpty) {
      children.add(const Padding(
        padding: EdgeInsets.only(top: 48),
        child: Center(
          child: Text('No transactions found.\nTap + to add one.',
              textAlign: TextAlign.center, style: AppText.small),
        ),
      ));
    }

    if (tx.hasMore) {
      children.add(Padding(
        padding: const EdgeInsets.only(top: 16),
        child: OutlinedButton(
          onPressed: tx.loadingMore
              ? null
              : () async {
                  final error = await tx.loadMore();
                  if (error != null && mounted) showSnack(context, error);
                },
          child: tx.loadingMore
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text('Load more (${tx.items.length} of ${tx.total})'),
        ),
      ));
    }
    children.add(const SizedBox(height: 80));

    return RefreshIndicator(
      onRefresh: () => tx.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tx = context.watch<TransactionProvider>();
    context.select<AuthProvider, String>((a) => a.user?.currency ?? 'PKR'); // rebuild on currency change

    return Column(
      children: [
        const ScreenHeader(
          title: 'Transactions',
          subtitle: 'Search and filter your records',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: TextField(
            onChanged: _onSearchChanged,
            style: AppText.body,
            decoration: InputDecoration(
              hintText: 'Search by note or category',
              hintStyle: AppText.small,
              prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: _border(AppColors.line),
              enabledBorder: _border(AppColors.line),
              focusedBorder: _border(AppColors.teal, 1.5),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CategoryChip(
                label: 'All',
                selected: tx.typeFilter == null,
                onTap: () => tx.setFilter(null),
              ),
              CategoryChip(
                label: 'Income',
                selected: tx.typeFilter == 'income',
                onTap: () => tx.setFilter('income'),
              ),
              CategoryChip(
                label: 'Expense',
                selected: tx.typeFilter == 'expense',
                onTap: () => tx.setFilter('expense'),
              ),
            ],
          ),
        ),
        Expanded(child: _list(tx)),
      ],
    );
  }
}
