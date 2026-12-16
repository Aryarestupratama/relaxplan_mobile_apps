import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Hari yang dilewati pada pratinjau (mockup 15): satu baris ringkas
/// "Min, 20 Des · Hari istirahat" di garis waktu (ikon bulan ada di rel).
/// Tidak dapat disunting dan tidak mendapat porsi.
///
/// Makna lewat teks, bukan warna saja (RULE-P052).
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
    final TextStyle muted = text.small.copyWith(color: colors.textSecondary);

    return Semantics(
      container: true,
      label: '$label. ${AppTexts.splitRestTitle}. ${AppTexts.splitRestNote}',
      excludeSemantics: true,
      child: Container(
        key: Key('split_rest_$date'),
        padding: EdgeInsets.symmetric(vertical: space.xs),
        child: Wrap(
          spacing: space.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(label, style: muted.copyWith(fontWeight: FontWeight.w700)),
            Text('·', style: muted),
            Text(AppTexts.splitRestTitle, style: muted),
          ],
        ),
      ),
    );
  }
}
