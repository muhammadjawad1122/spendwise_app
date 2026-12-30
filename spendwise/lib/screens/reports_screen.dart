import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/report.dart';
import '../providers/auth_provider.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/card_panel.dart';
import '../widgets/category_bar.dart';
import '../widgets/error_retry.dart';
import '../widgets/screen_header.dart';
import '../widgets/section_title.dart';
import '../widgets/summary_cards.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  Widget _bar(double value, double max, Color color) {
    double fraction = max <= 0 ? 0 : value / max;
    if (value > 0 && fraction < 0.03) fraction = 0.03; // keep tiny values visible
    return SizedBox(
      width: 14,
      child: FractionallySizedBox(
        heightFactor: fraction.clamp(0.0, 1.0).toDouble(),
        alignment: Alignment.bottomCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 14),
      child: Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: AppText.label),
        ],
      ),
    );
  }

  Widget _chart(List<MonthBar> bars) {
    double max = 0;
    for (final b in bars) {
      max = math.max(max, math.max(b.income, b.expense));
    }
    return SizedBox(
      height: 160,
      child: Row(
        children: bars
            .map((b) => Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _bar(b.income, max, AppColors.income),
                            const SizedBox(width: 4),
                            _bar(b.expense, max, AppColors.expense),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(b.label, style: AppText.label),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _body(ReportsProvider r) {
    final summary = r.summary;
    if (summary == null) {
      if (r.error != null) {
        return ErrorRetry(message: r.error!, onRetry: r.load);
      }
      return const Center(child: CircularProgressIndicator());
    }

    final totalSpent =
        r.categories.fold<double>(0, (sum, c) => sum + c.total);

    return RefreshIndicator(
      onRefresh: () => r.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                    label: 'Income', amount: summary.income, isIncome: true),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SummaryCard(
                    label: 'Expense', amount: summary.expense, isIncome: false),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CardPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                        child: Text('Income vs expense',
                            style: AppText.heading)),
                    _legend('Income', AppColors.income),
                    _legend('Expense', AppColors.expense),
                  ],
                ),
                const SizedBox(height: 16),
                _chart(r.bars),
              ],
            ),
          ),
          const SectionTitle(title: 'Top spending categories'),
          CardPanel(
            child: r.categories.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('No expenses in this month',
                        style: AppText.small),
                  )
                : Column(
                    children: r.categories
                        .map((c) => CategoryBar(
                              name: c.name,
                              color: c.color,
                              amount: c.total,
                              fraction:
                                  totalSpent <= 0 ? 0 : c.total / totalSpent,
                            ))
                        .toList(),
                  ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.watch<ReportsProvider>();
    context.select<AuthProvider, String>((a) => a.user?.currency ?? 'PKR'); // rebuild on currency change

    return Column(
      children: [
        ScreenHeader(
          title: 'Reports',
          bottom: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: r.previousMonth,
                icon: const Icon(Icons.chevron_left, color: Colors.white),
              ),
              Text(monthYear(r.selected), style: AppText.headerSub),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: r.canGoNext ? r.nextMonth : null,
                icon: Icon(Icons.chevron_right,
                    color: r.canGoNext ? Colors.white : Colors.white38),
              ),
            ],
          ),
        ),
        Expanded(child: _body(r)),
      ],
    );
  }
}
