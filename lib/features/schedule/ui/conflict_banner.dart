import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Ringkasan bentrok di atas timeline (mockup 13 dan 18, FR-P022): jumlah kelompok
/// blok yang bertumpuk dan tautan "Atur ulang". Kartu bertepi `warning`
/// (bukan merah); hanya saran.
class ConflictBanner extends StatelessWidget {
  const ConflictBanner({
    super.key,
    required this.count,
    required this.isToday,
    required this.targetTitle,
    required this.onReschedule,
    this.plain = false,
  });

  /// Tanpa kartu; teks ringkasan berwarna `warning` (Jadwal minggu).
  final bool plain;

  /// Jumlah kelompok bentrok pada hari itu.
  final int count;
  final bool isToday;

  /// Judul tugas yang dibuka "Atur ulang" (untuk pembaca layar).
  final String targetTitle;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      decoration: plain
          ? null
          : BoxDecoration(
              color: colors.card,
              borderRadius: RbRadius.card,
              border: Border.all(
                color: colors.warning,
                width: RbSize.borderWidth,
              ),
            ),
      padding: plain
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: space.md, vertical: space.xs),
      child: SizedBox(
        width: double.infinity,
        // Wrap: pada teks 200% tautan turun ke baris berikutnya.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: space.sm,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  RbIcons.clock,
                  size: RbSize.iconSmall,
                  color: colors.warning,
                ),
                SizedBox(width: space.sm),
                Flexible(
                  child: Text(
                    AppTexts.scheduleConflictSummary(count, isToday: isToday),
                    style: plain
                        ? context.rbText.small.copyWith(color: colors.warning)
                        : context.rbText.small,
                  ),
                ),
              ],
            ),
            Semantics(
              button: true,
              label: AppTexts.rescheduleBlockSemantics(targetTitle),
              excludeSemantics: true,
              onTap: onReschedule,
              child: TextButton(
                key: const Key('conflict_reschedule'),
                onPressed: onReschedule,
                child: Text(
                  AppTexts.rescheduleBlock,
                  style: context.rbText.small.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
