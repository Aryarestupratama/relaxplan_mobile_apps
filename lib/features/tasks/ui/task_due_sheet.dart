import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/ui/repeat_field.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/grouped_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';
import 'package:relaxplan/shared/widgets/time_wheel_dialog.dart';

/// Hasil sheet Tenggat dan pengingat. [offsets] null berarti mengikuti
/// pengaturan global (OQ-P77). [repeatChanged] benar bila pengguna mengubah
/// pengulangan di sheet ini.
typedef TaskDueResult = ({
  String? date,
  String? time,
  String? offsets,
  RepeatRule? repeat,
  bool repeatChanged,
});

/// Membuka sheet Tenggat dan pengingat (SCR-P11, mockup 11). Mengembalikan
/// null bila ditutup lewat panah kembali atau tarikan, tanpa mengubah
/// apa pun; "Selesai" mengembalikan isian terakhir.
Future<TaskDueResult?> showTaskDueSheet(
  BuildContext context, {
  required String? date,
  required String? time,
  required String? offsets,
  RepeatRule? repeat,
}) {
  return showModalBottomSheet<TaskDueResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // Pengurangan gerak: sheet langsung tampil (RULE-P055).
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) =>
        _TaskDueSheet(date: date, time: time, offsets: offsets, repeat: repeat),
  );
}

class _TaskDueSheet extends ConsumerStatefulWidget {
  const _TaskDueSheet({
    required this.date,
    required this.time,
    required this.offsets,
    required this.repeat,
  });

  final RepeatRule? repeat;
  final String? date;
  final String? time;
  final String? offsets;

  @override
  ConsumerState<_TaskDueSheet> createState() => _TaskDueSheetState();
}

class _TaskDueSheetState extends ConsumerState<_TaskDueSheet> {
  late String? _date = widget.date;
  late String? _time = widget.time;
  late String? _offsets = widget.offsets;
  late RepeatRule? _repeat = widget.repeat;
  bool _repeatChanged = false;
  String? _repeatError;

  Future<void> _pickDate() async {
    final DayClock clock = ref.read(dayClockProvider);
    final DateTime now = ref.read(clockProvider)();
    final DateTime initial =
        FloatingTime.parseDate(_date) ??
        FloatingTime.parseDate(clock.displayDate(now)) ??
        now;
    final DateTime first = DateTime(AppConstants.datePickerFirstYear);
    final DateTime last = DateTime(AppConstants.datePickerLastYear, 12, 31);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _date = FloatingTime.formatDate(picked);
      _repeatError = null;
    });
  }

  Future<void> _pickTime() async {
    final ({int hour, int minute})? current = FloatingTime.parseTime(_time);
    final TimeOfDay initial = current == null
        ? TimeOfDay.fromDateTime(ref.read(clockProvider)())
        : TimeOfDay(hour: current.hour, minute: current.minute);
    final TimeOfDay? picked = await showTimeWheel(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _time = FloatingTime.formatTime(picked.hour, picked.minute);
    });
  }

  /// Menghapus tenggat sekaligus jam dan pengingatnya.
  void _clearDue() {
    setState(() {
      _date = null;
      _time = null;
      _offsets = null;
      _repeatChanged = _repeatChanged || _repeat != null;
      _repeat = null;
      _repeatError = null;
    });
  }

  Future<void> _pickRepeat(String date) async {
    final ({RepeatRule? rule})? result =
        await AppBottomSheet.show<({RepeatRule? rule})>(
          context,
          title: AppTexts.repeatLabel,
          builder: (_) => _RepeatSheet(
            initial: _repeat,
            start: date,
            now: ref.read(clockProvider)(),
          ),
        );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _repeat = result.rule;
      _repeatChanged = true;
      _repeatError = null;
    });
  }

  void _done() {
    final String? date = _date;
    // Tanggal bisa diubah setelah akhir pengulangan dipilih.
    if (date != null && RepeatField.endsBeforeStart(_repeat, date)) {
      setState(() => _repeatError = AppTexts.repeatEndBeforeStart);
      return;
    }
    Navigator.of(context).pop((
      date: date,
      time: date == null ? null : _time,
      offsets: date == null ? null : _offsets,
      repeat: date == null ? null : _repeat,
      repeatChanged: _repeatChanged,
    ));
  }

  /// Mengetuk pilihan yang sedang dipakai mengembalikannya ke pengaturan
  /// global.
  void _toggleOffset(int minutes) {
    final String value = TaskReminderOptions.serialize(minutes);
    setState(() => _offsets = _offsets == value ? null : value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final String? date = _date;
    final String? time = _time;
    final bool hasDate = date != null;
    final List<int> chosen = TaskReminderOptions.parse(_offsets);
    final RepeatRule? repeat = _repeat;
    const List<int> presets = TaskReminderOptions.presets;
    // Teks besar: satu kolom agar label tidak terpotong.
    final int columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 1 : 2;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(
              left: space.sm,
              right: space.screenPadding,
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  key: const Key('task_due_sheet_back'),
                  tooltip: AppTexts.back,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(RbIcons.back, color: colors.primary),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(AppTexts.dueSheetTitle, style: text.h3),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GroupedCard(
                    children: <Widget>[
                      _DueRow(
                        key: const Key('task_due_sheet_date'),
                        icon: RbIcons.calendar,
                        label: AppTexts.dueSheetDate,
                        value: date == null
                            ? AppTexts.dueSheetNoTime
                            : TaskLabels.shortFormDate(date, now: now),
                        onTap: _pickDate,
                      ),
                      _DueRow(
                        key: const Key('task_due_sheet_time'),
                        icon: RbIcons.clock,
                        label: AppTexts.dueSheetTime,
                        value: time == null
                            ? AppTexts.dueSheetNoTime
                            : TaskLabels.time(time),
                        // Jam hanya berarti bila tanggal ada (Schema ENT-P03).
                        onTap: hasDate ? _pickTime : null,
                      ),
                      _DueRow(
                        key: const Key('task_due_sheet_repeat'),
                        icon: RbIcons.statCycle,
                        label: AppTexts.repeatLabel,
                        value: repeat == null
                            ? AppTexts.repeatOff
                            : RepeatField.freqLabel(repeat.freq),
                        onTap: date == null ? null : () => _pickRepeat(date),
                      ),
                    ],
                  ),
                  if (_repeatError case final String error)
                    Padding(
                      padding: EdgeInsets.only(top: space.xs),
                      child: Text(
                        error,
                        style: text.small.copyWith(color: colors.danger),
                      ),
                    ),
                  if (hasDate)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        key: const Key('task_due_sheet_clear'),
                        onPressed: _clearDue,
                        child: const Text(AppTexts.clearDue),
                      ),
                    ),
                  SizedBox(height: space.md),
                  Padding(
                    padding: EdgeInsets.only(bottom: space.sm),
                    child: Text(
                      AppTexts.dueSheetRemind,
                      style: text.small.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (int i = 0; i < presets.length; i += columns)
                    Padding(
                      padding: EdgeInsets.only(bottom: space.sm),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (int j = i; j < i + columns; j++) ...<Widget>[
                              if (j > i) SizedBox(width: space.sm),
                              Expanded(
                                child: _ReminderOption(
                                  key: Key(
                                    'task_reminder_option_${presets[j]}',
                                  ),
                                  label: TaskReminderOptions.label(presets[j]),
                                  selected:
                                      chosen.length == 1 &&
                                      chosen.first == presets[j],
                                  onTap: hasDate
                                      ? () => _toggleOffset(presets[j])
                                      : null,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  if (!hasDate)
                    Text(AppTexts.dueSheetNeedsDate, style: text.small),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: colors.hairline),
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.md,
              space.screenPadding,
              space.lg,
            ),
            child: TapShrink(
              child: FilledButton(
                key: const Key('task_due_sheet_done'),
                onPressed: _done,
                child: const Text(AppTexts.dueSheetDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sub-sheet "Ulangi"; ditutup tanpa "Selesai" tidak mengubah apa pun.
class _RepeatSheet extends StatefulWidget {
  const _RepeatSheet({
    required this.initial,
    required this.start,
    required this.now,
  });

  final RepeatRule? initial;
  final String start;
  final DateTime now;

  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  late RepeatRule? _rule = widget.initial;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          RepeatField(
            rule: _rule,
            start: widget.start,
            now: widget.now,
            errorText: _error,
            showLabel: false,
            onChanged: (RepeatRule? rule) => setState(() {
              _rule = rule;
              _error = null;
            }),
          ),
          SizedBox(height: space.lg),
          TapShrink(
            child: FilledButton(
              key: const Key('task_repeat_done'),
              onPressed: () {
                if (RepeatField.endsBeforeStart(_rule, widget.start)) {
                  setState(() => _error = AppTexts.repeatEndBeforeStart);
                  return;
                }
                Navigator.of(context).pop((rule: _rule));
              },
              child: const Text(AppTexts.dueSheetDone),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris "Tanggal", "Jam", atau "Ulangi": ikon, nama, nilai, dan panah.
class _DueRow extends StatelessWidget {
  const _DueRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool enabled = onTap != null;
    final Color ink = enabled ? colors.text : colors.textMuted;

    return Semantics(
      button: true,
      enabled: enabled,
      label: '$label, $value',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.md,
              vertical: space.xs,
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: RbSize.iconSmall, color: ink),
                SizedBox(width: space.sm),
                Text(label, style: text.small.copyWith(color: ink)),
                SizedBox(width: space.md),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: text.small.copyWith(color: ink),
                  ),
                ),
                SizedBox(width: space.xs),
                Icon(RbIcons.chevronRight, size: RbSize.iconSmall, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu pilihan pengingat: kotak abu, lavender dengan centang saat terpilih.
class _ReminderOption extends StatelessWidget {
  const _ReminderOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool enabled = onTap != null;
    final Color ink = enabled ? colors.text : colors.textMuted;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.soft : colors.surfaceAlt,
        borderRadius: RbRadius.card,
        child: InkWell(
          borderRadius: RbRadius.card,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.xs,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(label, style: text.small.copyWith(color: ink)),
                  ),
                  if (selected)
                    Icon(RbIcons.check, size: RbSize.iconSmall, color: ink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
