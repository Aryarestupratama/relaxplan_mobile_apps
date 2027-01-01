import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kotak syarat kata sandi di Daftar (mockup 5): tiap syarat berikon
/// lingkaran bercentang bila terpenuhi, lingkaran kosong bila belum.
/// Hanya memuat aturan yang dipakai server, yaitu panjang minimal
/// (OQ-P76); server tetap acuan (RULE-P023). Tanpa pengumuman per ketukan
/// agar pembaca layar tidak ramai.
class PasswordRules extends StatelessWidget {
  const PasswordRules({
    super.key,
    required this.password,
    this.flat = false,
    this.boxed = true,
  });

  /// Tanpa kotak, plus baris huruf dan angka (hanya petunjuk).
  final bool flat;
  final bool boxed;

  final String password;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      key: const Key('password_rules'),
      padding: flat || !boxed ? EdgeInsets.zero : EdgeInsets.all(space.md),
      decoration: flat || !boxed
          ? null
          : BoxDecoration(color: colors.tint, borderRadius: RbRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _RuleRow(
            label: AppTexts.passwordRuleLength(
              AppConstants.fallbackPasswordMinChars,
            ),
            met: password.length >= AppConstants.fallbackPasswordMinChars,
          ),
          if (flat)
            _RuleRow(
              label: AppTexts.passwordRuleMix,
              met:
                  password.contains(RegExp('[A-Za-z]')) &&
                  password.contains(RegExp('[0-9]')),
            ),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      container: true,
      label: AppTexts.passwordRuleSemantics(label, met: met),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            met ? RbIcons.ruleMet : RbIcons.ruleUnmet,
            size: RbSize.iconSmall,
            color: colors.primary,
          ),
          SizedBox(width: space.sm),
          Expanded(
            child: Text(
              label,
              style: text.small.copyWith(color: colors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
