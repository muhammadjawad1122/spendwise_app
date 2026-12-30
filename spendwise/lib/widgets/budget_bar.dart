import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Budget progress: teal normally, orange at 80%+, red when over budget.
class BudgetBar extends StatelessWidget {
  const BudgetBar({super.key, required this.budget});
  final Budget budget;

  @override
  Widget build(BuildContext context) {
    final color = budget.isOver
        ? AppColors.expense
        : budget.isWarning
            ? AppColors.warning
            : AppColors.teal;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(budget.category.name, style: AppText.bodyMedium),
              Text('${formatRs(budget.spent)} / ${formatRs(budget.limit)}',
                  style: AppText.small),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: budget.ratio,
              minHeight: 8,
              color: color,
              backgroundColor: AppColors.line,
            ),
          ),
        ],
      ),
    );
  }
}
