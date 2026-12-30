import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/card_panel.dart';
import '../widgets/donut_chart.dart';
import '../widgets/error_retry.dart';
import '../widgets/screen_header.dart';
import '../widgets/section_title.dart';
import '../widgets/summary_cards.dart';
import '../widgets/transaction_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onSeeAll});

  /// Called when "See all" is tapped (the shell switches to the list tab).
  final VoidCallback onSeeAll;

  Widget _body(DashboardProvider d) {
    final month = d.month;
    if (month == null) {
      if (d.error != null) {
        return ErrorRetry(message: d.error!, onRetry: d.load);
      }
      return const Center(child: CircularProgressIndicator());
    }

    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: () => d.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                    label: 'Income this month',
                    amount: month.income,
                    isIncome: true),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SummaryCard(
                    label: 'Expense this month',
                    amount: month.expense,
                    isIncome: false),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CardPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Spending by category', style: AppText.heading),
                const SizedBox(height: 14),
                if (d.shares.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text('No expenses this month yet',
                          style: AppText.small),
                    ),
                  )
                else
                  Row(
                    children: [
                      DonutChart(
                        shares: d.shares,
                        centerLabel: 'Spent',
                        centerValue: formatRs(month.expense),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: d.shares
                              .map((s) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                              color: s.color,
                                              shape: BoxShape.circle),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                              '${s.label}  ${(s.fraction * 100).round()}%',
                                              overflow: TextOverflow.ellipsis,
                                              style: AppText.body),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SectionTitle(
              title: 'Recent', actionText: 'See all', onAction: onSeeAll),
          if (d.recent.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('No transactions yet. Tap + to add one.',
                    style: AppText.small),
              ),
            )
          else
            ...d.recent.map((t) => TransactionTile(
                  item: t,
                  subtitle: '${t.category.name} - ${dayLabel(t.date, now)}',
                )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = context.watch<DashboardProvider>();
    final name = context.watch<AuthProvider>().user?.firstName ?? 'there';

    return Column(
      children: [
        ScreenHeader(
          title: 'Hello, $name',
          subtitle: monthYear(DateTime.now()),
          bottom: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: BalanceCard(amount: d.allTime?.balance ?? 0),
          ),
        ),
        Expanded(child: _body(d)),
      ],
    );
  }
}
