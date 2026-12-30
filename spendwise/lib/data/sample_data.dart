import '../models/budget.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

/// Local sample data for Week 12. Firebase / API data replaces this later.
class SampleData {
  /// Fixed "today" so screenshots always match the design (November 2026).
  static final DateTime today = DateTime(2026, 11, 25);

  static const food = SpendCategory('Food', '🍔', AppColors.teal);
  static const transport = SpendCategory('Transport', '🚌', AppColors.warning);
  static const bills = SpendCategory('Bills', '💡', AppColors.purple);
  static const education = SpendCategory('Education', '🎓', AppColors.slate);
  static const shopping = SpendCategory('Shopping', '🛍', AppColors.slate);
  static const entertainment =
      SpendCategory('Entertainment', '🎬', AppColors.slate);
  static const health = SpendCategory('Health', '💊', AppColors.slate);
  static const income = SpendCategory('Income', '💼', AppColors.income);

  /// Categories shown in the Add transaction picker (same six as the design).
  static const categories = [
    food, transport, bills, education, shopping, health,
  ];

  static final List<TransactionItem> transactions = [
    TransactionItem(id: '1', title: 'Freelance project', category: income,
        amount: 12000, type: TxType.income, date: DateTime(2026, 11, 25),
        emoji: '💼'),
    TransactionItem(id: '2', title: 'Lunch', category: food,
        amount: 450, type: TxType.expense, date: DateTime(2026, 11, 25),
        note: 'Lunch with friends'),
    TransactionItem(id: '3', title: 'Bus pass', category: transport,
        amount: 1500, type: TxType.expense, date: DateTime(2026, 11, 24)),
    TransactionItem(id: '4', title: 'Electricity bill', category: bills,
        amount: 3200, type: TxType.expense, date: DateTime(2026, 11, 24)),
    TransactionItem(id: '5', title: 'Pocket money', category: income,
        amount: 8000, type: TxType.income, date: DateTime(2026, 11, 24),
        emoji: '💵'),
    TransactionItem(id: '6', title: 'Groceries', category: food,
        amount: 4730, type: TxType.expense, date: DateTime(2026, 11, 20)),
    TransactionItem(id: '7', title: 'Rickshaw', category: transport,
        amount: 1460, type: TxType.expense, date: DateTime(2026, 11, 18)),
    TransactionItem(id: '8', title: 'Mobile package', category: bills,
        amount: 500, type: TxType.expense, date: DateTime(2026, 11, 15)),
    TransactionItem(id: '9', title: 'Books', category: education,
        amount: 1800, type: TxType.expense, date: DateTime(2026, 11, 12)),
    TransactionItem(id: '10', title: 'Movie night', category: entertainment,
        amount: 1160, type: TxType.expense, date: DateTime(2026, 11, 10)),
    TransactionItem(id: '11', title: 'Monthly stipend', category: income,
        amount: 40000, type: TxType.income, date: DateTime(2026, 11, 1),
        emoji: '🏦'),
  ];

  /// Newest first. Ties keep their original order (stable).
  static List<TransactionItem> get newestFirst {
    final indexed = transactions.asMap().entries.toList();
    indexed.sort((a, b) {
      final c = b.value.date.compareTo(a.value.date);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
    return indexed.map((e) => e.value).toList();
  }

  static double get totalIncome => transactions
      .where((t) => t.isIncome)
      .fold<double>(0, (sum, t) => sum + t.amount);

  static double get totalExpense => transactions
      .where((t) => !t.isIncome)
      .fold<double>(0, (sum, t) => sum + t.amount);

  static double get balance => totalIncome - totalExpense;

  /// Top 3 expense categories plus "Other", used by the donut chart.
  static List<CategoryShare> get spendingByCategory {
    final totals = <SpendCategory, double>{};
    for (final t in transactions) {
      if (!t.isIncome) {
        totals[t.category] = (totals[t.category] ?? 0) + t.amount;
      }
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = totalExpense;
    final shares = <CategoryShare>[];
    double other = 0;
    for (int i = 0; i < sorted.length; i++) {
      final e = sorted[i];
      if (i < 3) {
        shares.add(
            CategoryShare(e.key.name, e.value, e.value / total, e.key.color));
      } else {
        other += e.value;
      }
    }
    if (other > 0) {
      shares.add(CategoryShare('Other', other, other / total, AppColors.slate));
    }
    return shares;
  }

  static const budgets = [
    Budget(category: food, spent: 8000, limit: 10000),
    Budget(category: transport, spent: 3000, limit: 5000),
    Budget(category: bills, spent: 9500, limit: 9000),
  ];

  static const months = [
    MonthStat('Jun', 0.70, 0.52),
    MonthStat('Jul', 0.76, 0.58),
    MonthStat('Aug', 0.66, 0.48),
    MonthStat('Sep', 0.84, 0.60),
    MonthStat('Oct', 0.80, 0.55),
    MonthStat('Nov', 0.84, 0.22),
  ];
}
