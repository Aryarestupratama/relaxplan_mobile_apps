import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Isian teks (CMP-P18): label terlihat di atas, tepi 1dp `inputBorder`,
/// cincin `primary` saat fokus, galat di bawah dengan ikon dan teks.
///
/// Galat dikelola pemanggil lewat [errorText] dan diumumkan ke pembaca layar.
class InputField extends StatelessWidget {
  const InputField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.autocorrect = true,
    this.autofocus = false,
    this.autofillHints,
    this.suffix,
    this.filled = false,
    this.showLabel = true,
    this.borderRadius,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Menyamarkan isi (kata sandi). Hanya untuk isian satu baris.
  final bool obscureText;
  final bool autocorrect;
  final bool autofocus;
  final Iterable<String>? autofillHints;

  /// Widget di ujung kanan isian (mis. tombol tampilkan kata sandi).
  final Widget? suffix;

  /// Latar abu muda tanpa garis tepi (kartu Bagi dengan AI).
  final bool filled;

  /// `false`: label tidak digambar, tetapi tetap dibaca pembaca layar.
  final bool showLabel;

  /// Mengganti radius tepi isian.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? error = errorText;
    final bool hasError = error != null;
    final bool soft = SoftFields.of(context);

    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: borderRadius ?? (soft ? RbRadius.card : RbRadius.input),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Label terlihat disembunyikan dari pembaca layar dan dipasang pada
        // isiannya, supaya TalkBack menyebut nama kolom saat fokus (NFR-P03).
        if (showLabel) ...<Widget>[
          ExcludeSemantics(
            child: Text(
              label,
              style: text.small.copyWith(
                color: colors.primary,
                fontWeight: soft ? FontWeight.w700 : null,
              ),
            ),
          ),
          SizedBox(height: space.xs),
        ],
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            minLines: minLines,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            obscureText: obscureText,
            autocorrect: autocorrect,
            autofocus: autofocus,
            autofillHints: autofillHints,
            style: text.body,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: text.body.copyWith(color: colors.textMuted),
              suffixIcon: suffix,
              isDense: false,
              filled: filled ? true : null,
              fillColor: filled ? colors.surfaceAlt : null,
              contentPadding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.md,
              ),
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              enabledBorder: border(
                hasError
                    ? colors.danger
                    : filled
                    ? Colors.transparent
                    : (soft ? colors.border : colors.inputBorder),
                RbSize.borderWidth,
              ),
              focusedBorder: border(
                hasError ? colors.danger : colors.primary,
                RbSize.borderWidthSelected,
              ),
            ),
          ),
        ),
        if (error != null)
          Staggered(
            duration: RbMotion.normal,
            children: <Widget>[
              Semantics(
                liveRegion: true,
                container: true,
                child: Padding(
                  padding: EdgeInsets.only(top: space.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        RbIcons.errorField,
                        size: RbSize.iconSmall,
                        color: colors.danger,
                      ),
                      SizedBox(width: space.xs),
                      Expanded(
                        child: Text(
                          error,
                          style: text.small.copyWith(color: colors.danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Gaya kolom lembut (mockup Daftar dan Masuk): garis tipis, sudut lebih
/// bulat, label tebal. Berlaku untuk semua [InputField] di bawahnya.
class SoftFields extends InheritedWidget {
  const SoftFields({required super.child, super.key});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SoftFields>() != null;

  @override
  bool updateShouldNotify(SoftFields oldWidget) => false;
}
