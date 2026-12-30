import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Full-width button. [outlined] gives the white style.
/// [loading] shows a spinner and disables the button while waiting for the server.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button));
    const padding = EdgeInsets.symmetric(vertical: 15);
    const text = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    final VoidCallback? action = loading ? null : onPressed;

    final Widget content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: outlined ? AppColors.teal : Colors.white,
            ),
          )
        : Text(label);

    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              onPressed: action,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.line),
                shape: shape,
                padding: padding,
                textStyle: text,
              ),
              child: content,
            )
          : FilledButton(
              onPressed: action,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF6FA8A3),
                disabledForegroundColor: Colors.white,
                shape: shape,
                padding: padding,
                textStyle: text,
              ),
              child: content,
            ),
    );
  }
}
