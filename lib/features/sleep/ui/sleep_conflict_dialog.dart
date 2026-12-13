import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';

/// Pilihan pengguna pada dialog bentrok jam tidur (FR-P026).
enum SleepChoice {
  /// Geser blok ke jam bangun pada tanggal yang sama.
  shift,

  /// Kembali ke formulir untuk memilih jam lain.
  pickAnother,

  /// Simpan apa adanya.
  keep,
}

/// Dialog bentrok jam tidur (SCR-P32, FR-P026): menawarkan geser ke pagi
/// (hanya bila [shiftedStart] diberikan), pindah ke slot lain, atau tetap.
/// Hanya saran: nadanya tidak menghakimi, tanpa merah (RULE-P052), dan
/// memuat catatan gaya hidup (RULE-P046). Mengembalikan null bila ditutup
/// tanpa memilih (ketukan di luar atau tombol kembali); pemanggil
/// memperlakukannya seperti [SleepChoice.pickAnother], jadi tidak ada yang
/// tersimpan atau berubah.
Future<SleepChoice?> showSleepConflictDialog(
  BuildContext context, {
  String? shiftedStart,
  bool shiftedIsMorning = true,
}) {
  return showDialog<SleepChoice>(
    context: context,
    // Pengurangan gerak: dialog langsung tampil (RULE-P055).
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (BuildContext dialogContext) => _SleepConflictDialog(
      shiftedStart: shiftedStart,
      shiftedIsMorning: shiftedIsMorning,
    ),
  );
}

class _SleepConflictDialog extends StatelessWidget {
  const _SleepConflictDialog({
    required this.shiftedStart,
    required this.shiftedIsMorning,
  });

  final String? shiftedStart;
  final bool shiftedIsMorning;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? shifted = shiftedStart;

    return AlertDialog(
      key: const Key('sleep_conflict_dialog'),
      backgroundColor: colors.card,
      // Elevasi 0 agar Material 3 tidak menambah tint pada latar putih.
      elevation: 0,
      scrollable: true,
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
      title: Text(AppTexts.sleepConflictTitle, style: text.h2),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(AppTexts.sleepConflictBody, style: text.body),
          SizedBox(height: space.sm),
          Text(
            AppTexts.sleepConflictDecision,
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.lg),
          if (shifted != null) ...<Widget>[
            Semantics(
              button: true,
              label: AppTexts.sleepConflictShiftSemantics(
                TaskLabels.time(shifted),
              ),
              excludeSemantics: true,
              child: FilledButton(
                key: const Key('sleep_shift_button'),
                onPressed: () => Navigator.of(context).pop(SleepChoice.shift),
                child: Text(
                  AppTexts.sleepConflictShift(
                    TaskLabels.time(shifted),
                    morning: shiftedIsMorning,
                  ),
                ),
              ),
            ),
            SizedBox(height: space.sm),
          ],
          OutlinedButton(
            key: const Key('sleep_pick_button'),
            // Pilihan paling aman (tidak mengubah apa pun) mendapat fokus awal.
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(SleepChoice.pickAnother),
            child: const Text(AppTexts.sleepConflictPick),
          ),
          SizedBox(height: space.sm),
          TextButton(
            key: const Key('sleep_keep_button'),
            onPressed: () => Navigator.of(context).pop(SleepChoice.keep),
            child: const Text(AppTexts.sleepConflictKeep),
          ),
          SizedBox(height: space.lg),
          const LifestyleNote(),
        ],
      ),
    );
  }
}
