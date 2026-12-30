import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Teal header used at the top of every screen except Login.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.teal,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(showBack ? 4 : 20, 12, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showBack)
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  Expanded(child: Text(title, style: AppText.title)),
                ],
              ),
              if (subtitle != null)
                Padding(
                  padding: EdgeInsets.only(left: showBack ? 48 : 0, top: 2),
                  child: Text(subtitle!, style: AppText.headerSub),
                ),
              ?bottom,
            ],
          ),
        ),
      ),
    );
  }
}
