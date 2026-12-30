import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// One row in the Profile list: title on the left, value or widget on the right.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.value,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final String title;
  final String? value;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.background)),
        ),
        child: Row(
          children: [
            Expanded(child: Text(title, style: AppText.body)),
            if (value != null) Text(value!, style: AppText.small),
            ?trailing,
            if (showChevron)
              const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
