import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/category_provider.dart';
import '../theme/app_theme.dart';
import '../utils/snack.dart';
import '../widgets/category_sheet.dart';
import '../widgets/error_retry.dart';
import '../widgets/screen_header.dart';
import '../widgets/section_title.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  Future<void> _delete(BuildContext context, SpendCategory c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text('"${c.name}" will be removed.'),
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
    if (confirmed != true || !context.mounted) return;
    final error = await context.read<CategoryProvider>().delete(c);
    if (!context.mounted) return;
    showSnack(context, error ?? '${c.name} deleted');
  }

  Widget _row(BuildContext context, SpendCategory c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.background)),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: c.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(c.name, style: AppText.body),
            ),
          ),
          if (c.isDefault)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text('Default', style: AppText.label),
            )
          else ...[
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Edit',
              onPressed: () => showCategorySheet(context, existing: c),
              icon: const Icon(Icons.edit_outlined,
                  size: 20, color: AppColors.muted),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: 'Delete',
              onPressed: () => _delete(context, c),
              icon: const Icon(Icons.delete_outline,
                  size: 20, color: AppColors.expense),
            ),
          ],
        ],
      ),
    );
  }

  Widget _body(BuildContext context, CategoryProvider cats) {
    if (cats.loading && cats.all.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (cats.error != null && cats.all.isEmpty) {
      return ErrorRetry(message: cats.error!, onRetry: cats.load);
    }
    return RefreshIndicator(
      onRefresh: () => cats.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          const SectionTitle(title: 'Expense categories'),
          ...cats.byType(false).map((c) => _row(context, c)),
          const SectionTitle(title: 'Income categories'),
          ...cats.byType(true).map((c) => _row(context, c)),
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'Default categories are locked. You can edit or delete the ones you add. '
              'A category with transactions cannot be deleted.',
              style: AppText.label,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CategoryProvider>();

    return Scaffold(
      body: Column(
        children: [
          const ScreenHeader(
            title: 'Categories',
            subtitle: 'Add your own categories',
            showBack: true,
          ),
          Expanded(child: _body(context, cats)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCategorySheet(context),
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
