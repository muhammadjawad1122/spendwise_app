import 'package:flutter/material.dart';
import 'transaction.dart';

class Budget {
  final SpendCategory category;
  final double spent;
  final double limit;
  const Budget({
    required this.category,
    required this.spent,
    required this.limit,
  });

  double get ratio => (spent / limit).clamp(0.0, 1.0).toDouble();
  bool get isOver => spent > limit;
  bool get isWarning => !isOver && spent / limit >= 0.8;
}

/// One month in the income vs expense chart (values are 0..1 bar heights).
class MonthStat {
  final String label;
  final double income;
  final double expense;
  const MonthStat(this.label, this.income, this.expense);
}

/// One slice of the spending donut chart.
class CategoryShare {
  final String label;
  final double amount;
  final double fraction;
  final Color color;
  const CategoryShare(this.label, this.amount, this.fraction, this.color);
}
