import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pil bertepi `inputBorder` berisi ikon, nilai, dan panah kecil (CMP-P10).
/// Membuka pemilih sistem lewat [onTap]; [onTap] null menonaktifkan pil.
class DateTimePill extends StatelessWidget {
  const DateTimePill({
    super.key,
    required this.icon,
    required this.hint,
    required this.semanticsLabel,
    this.value,
    this.onTap,
    this.stretch = false,
    this.showChevron = true,
    this.fieldStyle = false,
    this.showIcon = true,
    this.soft = false,
  });

  final IconData icon;

  /// Teks bila belum ada nilai.
  final String hint;

  /// Nilai terformat, atau null bila belum dipilih.
  final String? value;

  /// Nama kontrol untuk pembaca layar (mis. "Tanggal tenggat").
  final String semanticsLabel;
  final VoidCallback? onTap;

  /// Mengisi lebar yang tersedia dengan isi di tengah (mockup 8).
  final bool stretch;

  /// Panah kecil di ujung pil; mockup 8 tidak memakainya.
  final bool showChevron;

  /// Bentuk kolom isian (mockup 13): sudut [RbRadius.input], nilai rata kiri,
  /// dan ikon di ujung kanan.
  final bool fieldStyle;

  /// Ikon di depan nilai (mockup 38 tidak memakainya).
  final bool showIcon;

  /// Latar abu muda tanpa garis tepi (mockup 38).
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? shown = value;
    final bool enabled = onTap != null;
    final Color ink = enabled ? colors.primary : colors.textMuted;
    final BorderRadius radius = fieldStyle ? RbRadius.input : RbRadius.pill;
    final Widget valueText = Text(
      shown ?? hint,
      style: (soft ? text.small : text.body).copyWith(
        color: shown == null ? colors.textMuted : ink,
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: shown == null ? semanticsLabel : '$semanticsLabel, $shown',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          padding: EdgeInsets.symmetric(horizontal: space.lg),
          decoration: BoxDecoration(
            borderRadius: radius,
            color: soft ? colors.surfaceAlt : null,
            border: soft
                ? null
                : Border.all(
                    color: enabled ? colors.inputBorder : colors.border,
                    width: RbSize.borderWidth,
                  ),
          ),
          child: fieldStyle
              ? Row(
                  children: <Widget>[
                    Expanded(child: valueText),
                    SizedBox(width: space.sm),
                    Icon(icon, size: RbSize.iconSmall, color: ink),
                  ],
                )
              : Row(
                  mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: stretch
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: <Widget>[
                    if (showIcon) ...<Widget>[
                      Icon(icon, size: RbSize.iconSmall, color: ink),
                      SizedBox(width: space.sm),
                    ],
                    Flexible(child: valueText),
                    if (showChevron) ...<Widget>[
                      SizedBox(width: space.sm),
                      Icon(RbIcons.expand, size: RbSize.iconSmall, color: ink),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
