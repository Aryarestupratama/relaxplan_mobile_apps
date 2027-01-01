import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/sleep/ui/sleep_choice_card.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Pilihan pengguna pada dialog bentrok jam tidur (FR-P026).
enum SleepChoice {
  /// Geser blok ke jam bangun pada tanggal yang sama.
  shift,

  /// Kembali ke formulir untuk memilih jam lain.
  pickAnother,

  /// Simpan apa adanya.
  keep,
}

/// Dialog bentrok jam tidur (SCR-P32, FR-P026): tiga baris
/// pilihan (geser ke pagi bila [shiftedStart] diberikan, pindah ke slot
/// lain, tetap), satu tombol "Terapkan", dan tautan "Kembali".
/// [startTime] adalah jam mulai blok (`HH:mm`) yang disebut di kalimat
/// pembuka dan di pilihan "Tetap".
///
/// Hanya saran: nadanya tidak menghakimi, tanpa merah (RULE-P052), dan
/// memuat catatan gaya hidup (RULE-P046). Pilihan awal adalah geser bila
/// ada (disarankan), selain itu pindah ke slot lain. Mengembalikan null
/// bila ditutup tanpa menerapkan ("Kembali", ketukan di luar, tombol
/// kembali sistem); pemanggil memperlakukannya seperti
/// [SleepChoice.pickAnother], jadi tidak ada yang tersimpan atau berubah.
Future<SleepChoice?> showSleepConflictDialog(
  BuildContext context, {
  required String startTime,
  String? shiftedStart,
  bool shiftedIsMorning = true,
}) {
  return showAppDialog<SleepChoice>(
    context: context,
    // Pengurangan gerak: dialog langsung tampil (RULE-P055).
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (BuildContext dialogContext) => _SleepConflictDialog(
      startTime: startTime,
      shiftedStart: shiftedStart,
      shiftedIsMorning: shiftedIsMorning,
    ),
  );
}

class _SleepConflictDialog extends StatefulWidget {
  const _SleepConflictDialog({
    required this.startTime,
    required this.shiftedStart,
    required this.shiftedIsMorning,
  });

  final String startTime;
  final String? shiftedStart;
  final bool shiftedIsMorning;

  @override
  State<_SleepConflictDialog> createState() => _SleepConflictDialogState();
}

class _SleepConflictDialogState extends State<_SleepConflictDialog> {
  late SleepChoice _selected = widget.shiftedStart == null
      ? SleepChoice.pickAnother
      : SleepChoice.shift;

  static String _withHint(String title, String hint) => '$title. $hint';

  static String _shiftSemantics(String shifted) =>
      '${AppTexts.sleepConflictShiftSemantics(TaskLabels.time(shifted))}. '
      '${AppTexts.sleepConflictRecommended}';

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? shifted = widget.shiftedStart;
    final String start = TaskLabels.time(widget.startTime);
    final String keepTitle = AppTexts.sleepConflictKeep(start);

    return AlertDialog(
      key: const Key('sleep_conflict_dialog'),
      backgroundColor: colors.card,
      // Elevasi 0 agar Material 3 tidak menambah tint pada latar putih.
      elevation: 0,
      scrollable: true,
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: RbSize.sleepDialogIconTile,
              height: RbSize.sleepDialogIconTile,
              decoration: BoxDecoration(
                color: colors.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(RbIcons.sleep, color: colors.primary),
            ),
          ),
          SizedBox(height: space.md),
          Semantics(
            header: true,
            child: Text(AppTexts.sleepConflictTitle, style: text.h3),
          ),
          SizedBox(height: space.sm),
          Text(AppTexts.sleepConflictBody(start), style: text.small),
          SizedBox(height: space.md),
          ClipRRect(
            borderRadius: RbRadius.card,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (shifted != null) ...<Widget>[
                  SleepChoiceCard(
                    key: const Key('sleep_shift_option'),
                    title: AppTexts.sleepConflictShift(
                      TaskLabels.time(shifted),
                      morning: widget.shiftedIsMorning,
                    ),
                    hint: AppTexts.sleepConflictRecommended,
                    selected: _selected == SleepChoice.shift,
                    semanticsLabel: _shiftSemantics(shifted),
                    onTap: () => setState(() => _selected = SleepChoice.shift),
                  ),
                  Divider(height: 1, color: colors.border),
                ],
                SleepChoiceCard(
                  key: const Key('sleep_pick_option'),
                  title: AppTexts.sleepConflictPick,
                  hint: AppTexts.sleepConflictPickHint,
                  selected: _selected == SleepChoice.pickAnother,
                  semanticsLabel: _withHint(
                    AppTexts.sleepConflictPick,
                    AppTexts.sleepConflictPickHint,
                  ),
                  onTap: () =>
                      setState(() => _selected = SleepChoice.pickAnother),
                ),
                Divider(height: 1, color: colors.border),
                SleepChoiceCard(
                  key: const Key('sleep_keep_option'),
                  title: keepTitle,
                  hint: AppTexts.sleepConflictKeepHint,
                  selected: _selected == SleepChoice.keep,
                  semanticsLabel: _withHint(
                    keepTitle,
                    AppTexts.sleepConflictKeepHint,
                  ),
                  onTap: () => setState(() => _selected = SleepChoice.keep),
                ),
              ],
            ),
          ),
          SizedBox(height: space.lg),
          TapShrink(
            child: FilledButton(
              key: const Key('sleep_apply_button'),
              onPressed: () => Navigator.of(context).pop(_selected),
              child: const Text(AppTexts.sleepConflictApply),
            ),
          ),
          SizedBox(height: space.xs),
          TextButton(
            key: const Key('sleep_back_button'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppTexts.back),
          ),
        ],
      ),
    );
  }
}
