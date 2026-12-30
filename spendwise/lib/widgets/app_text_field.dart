import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Label above a rounded text field. Set [isPassword] for the Show/Hide toggle.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.initialValue,
    this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.trailing,
    this.readOnly = false,
    this.onTap,
    this.validator,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final String? hint;
  final String? initialValue;
  final TextEditingController? controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final Widget? trailing;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final void Function(String)? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Text(widget.label, style: AppText.label),
        ),
        TextFormField(
          controller: widget.controller,
          initialValue: widget.controller == null ? widget.initialValue : null,
          obscureText: widget.isPassword && _hidden,
          keyboardType: widget.keyboardType,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          validator: widget.validator,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onSubmitted,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppText.body,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppText.small,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            suffixIcon: widget.isPassword
                ? TextButton(
                    onPressed: () => setState(() => _hidden = !_hidden),
                    child: Text(_hidden ? 'Show' : 'Hide', style: AppText.small),
                  )
                : widget.trailing,
            border: _border(AppColors.line),
            enabledBorder: _border(AppColors.line),
            focusedBorder: _border(AppColors.teal, 1.5),
            errorBorder: _border(AppColors.expense),
            focusedErrorBorder: _border(AppColors.expense, 1.5),
          ),
        ),
      ],
    );
  }
}
