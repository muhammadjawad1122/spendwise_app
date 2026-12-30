import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// One spending category: name, amount, share and a colored progress bar.
class CategoryBar extends StatelessWidget {
  const CategoryBar({
    super.key,
    required this.name,
    required this.color,
    required this.amount,
    required this.fraction,
  });

  final String name;
  final Color color;
  final double amount;
  final double fraction; // 0..1 share of the total

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                  width: 10,
                  height: 10,
                  decoration:
                      BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(name, style: AppText.bodyMedium)),
              Text('${formatRs(amount)}  ${(fraction * 100).round()}%',
                  style: AppText.small),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0).toDouble(),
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
