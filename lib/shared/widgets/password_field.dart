import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';

/// Isian kata sandi: [InputField] tersamar dengan tombol tampilkan atau
/// sembunyikan (target sentuh 48dp, label untuk pembaca layar).
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = AppTexts.passwordLabel,
    this.errorText,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.filled = false,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool filled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return InputField(
      label: widget.label,
      controller: widget.controller,
      errorText: widget.errorText,
      filled: widget.filled,
      obscureText: !_visible,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      suffix: IconButton(
        constraints: const BoxConstraints(
          minWidth: RbSize.touchTarget,
          minHeight: RbSize.touchTarget,
        ),
        tooltip: _visible ? AppTexts.hidePassword : AppTexts.showPassword,
        icon: Icon(
          _visible ? RbIcons.hidePassword : RbIcons.showPassword,
          size: RbSize.iconSmall,
          color: colors.textSecondary,
        ),
        onPressed: () => setState(() => _visible = !_visible),
      ),
    );
  }
}
