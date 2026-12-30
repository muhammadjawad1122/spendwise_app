import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Section heading with an optional link on the right ("See all", "Edit").
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppText.heading),
          if (actionText != null)
            GestureDetector(
              onTap: onAction,
              child: Text(actionText!, style: AppText.link),
            ),
        ],
      ),
    );
  }
}
