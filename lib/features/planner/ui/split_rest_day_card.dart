import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Hari yang dilewati pada pratinjau (mockup 11): kartu pastel dengan ikon
/// bulan, "Hari istirahat", dan keterangan bahwa hari itu dilewati sesuai
/// pilihan pengguna. Tidak dapat disunting dan tidak mendapat porsi.
///
/// Makna lewat ikon dan teks, bukan warna saja (RULE-P052).
class SplitRestDayCard extends StatelessWidget {
  const SplitRestDayCard({required this.date, required this.now, super.key});

  /// `YYYY-MM-DD`.
  final String date;

  /// Untuk menentukan perlu tidaknya tahun pada tanggal.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String label = TaskLabels.shortFormDate(date, now: now);

    return Semantics(
      container: true,
      label: '$label. ${AppTexts.splitRestTitle}. ${AppTexts.splitRestNote}',
      excludeSemantics: true,
      child: Container(
        key: Key('split_rest_$date'),
        padding: EdgeInsets.all(space.cardPadding),
        decoration: BoxDecoration(
          color: colors.softMint,
          borderRadius: RbRadius.card,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: RbSize.splitRestIconCircle,
              height: RbSize.splitRestIconCircle,
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
              ),
              child: Icon(
                RbIcons.sleep,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: text.small.copyWith(color: colors.textSecondary),
                  ),
                  Text(
                    AppTexts.splitRestTitle,
                    style: text.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    AppTexts.splitRestNote,
                    style: text.small.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
