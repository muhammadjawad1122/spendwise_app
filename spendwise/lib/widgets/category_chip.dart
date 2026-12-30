import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Rounded selectable chip (category picker, filters).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    this.emoji = '',
    this.selected = false,
    this.onTap,
  });

  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border:
              Border.all(color: selected ? AppColors.teal : AppColors.line),
        ),
        child: Text(
          emoji.isEmpty ? label : '$emoji $label',
          style: TextStyle(
            fontSize: 14,
            color: selected ? AppColors.teal : AppColors.ink,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
