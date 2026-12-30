import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// One slice of the spending donut chart.
class CategoryShare {
  final String label;
  final double amount;
  final double fraction;
  final Color color;
  const CategoryShare(this.label, this.amount, this.fraction, this.color);
}

/// Totals for a period.
class StatsSummary {
  final double income;
  final double expense;
  final double balance;
  const StatsSummary(this.income, this.expense, this.balance);
}

/// How much was spent in one category.
class CategoryStat {
  final String name;
  final Color color;
  final double total;
  const CategoryStat(this.name, this.color, this.total);
}

/// Income and expense of one month, as returned by /api/stats/monthly.
class MonthTotals {
  final int month; // 1..12
  final double income;
  final double expense;
  const MonthTotals(this.month, this.income, this.expense);
}

/// One pair of bars in the Reports chart.
class MonthBar {
  final String label;
  final double income;
  final double expense;
  const MonthBar(this.label, this.income, this.expense);
}

/// Top 3 categories plus "Other", for the donut chart.
List<CategoryShare> buildShares(List<CategoryStat> stats) {
  final sorted = [...stats]..sort((a, b) => b.total.compareTo(a.total));
  final total = sorted.fold<double>(0, (sum, s) => sum + s.total);
  if (total <= 0) return [];
  final shares = <CategoryShare>[];
  double other = 0;
  for (int i = 0; i < sorted.length; i++) {
    final s = sorted[i];
    if (i < 3) {
      shares.add(CategoryShare(s.name, s.total, s.total / total, s.color));
    } else {
      other += s.total;
    }
  }
  if (other > 0) {
    shares.add(CategoryShare('Other', other, other / total, AppColors.slate));
  }
  return shares;
}
