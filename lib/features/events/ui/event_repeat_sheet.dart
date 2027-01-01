import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/ui/repeat_field.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/stepper_row.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Hasil sheet "Ulangi"; `rule` null berarti tidak berulang.
typedef RepeatChoice = ({RepeatRule? rule});

/// Sheet "Ulangi" pada form acara (mockup "Ulangi (Sheet)"). Pilihan baru
/// berlaku lewat "Selesai"; kembali atau menutup sheet mengembalikan null.
Future<RepeatChoice?> showEventRepeatSheet(
  BuildContext context, {
  required RepeatRule? rule,
  required String start,
  required DateTime now,
}) {
  return AppBottomSheet.show<RepeatChoice>(
    context,
    builder: (_) => _RepeatSheet(rule: rule, start: start, now: now),
  );
}

class _RepeatSheet extends StatefulWidget {
  const _RepeatSheet({
    required this.rule,
    required this.start,
    required this.now,
  });

  final RepeatRule? rule;

  /// Tanggal awal (`YYYY-MM-DD`).
  final String start;
  final DateTime now;

  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  late RepeatRule? _rule = widget.rule;

  DateTime get _first => FloatingTime.parseDate(widget.start) ?? widget.now;

  void _setFreq(RepeatFreq? freq) {
    final RepeatRule? old = _rule;
    if (freq == old?.freq) {
      return;
    }
    setState(() {
      _rule = freq == null
          ? null
          : RepeatRule(
              freq: freq,
              weekdays: old?.weekdays ?? const <int>{},
              until: old?.until,
              count: old?.count,
            );
    });
  }

  void _setEnd(RepeatRule current, {DateTime? until, int? count}) {
    setState(() {
      _rule = RepeatRule(
        freq: current.freq,
        weekdays: current.weekdays,
        until: until,
        count: count,
        monthDay: current.monthDay,
      );
    });
  }

  void _toggleDay(RepeatRule current, Set<int> days, int day) {
    setState(() {
      _rule = RepeatRule(
        freq: current.freq,
        weekdays: days.contains(day)
            ? days.difference(<int>{day})
            : days.union(<int>{day}),
        until: current.until,
        count: current.count,
      );
    });
  }

  /// Bawaan akhir tanggal: kemunculan kelima.
  DateTime _defaultUntil(RepeatRule current) => RepeatRule(
    freq: current.freq,
    weekdays: current.weekdays,
  ).occurrences(_first).elementAt(4);

  Future<void> _pickUntil(RepeatRule current) async {
    final DateTime first = DateUtils.dateOnly(_first);
    final DateTime initial = DateUtils.dateOnly(
      current.until ?? _defaultUntil(current),
    );
    final DateTime last = DateTime(AppConstants.datePickerLastYear, 12, 31);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (picked != null && mounted) {
      _setEnd(
        current,
        until: DateTime.utc(picked.year, picked.month, picked.day),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final RepeatRule? current = _rule;
    final DateTime? until = current?.until;
    final int? count = current?.count;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: space.sm),
          child: Row(
            children: <Widget>[
              IconButton(
                tooltip: AppTexts.back,
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(RbIcons.back, color: colors.primary),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(AppTexts.repeatLabel, style: text.h3),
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
                _Group(
                  children: <Widget>[
                    _Option(
                      key: const Key('repeat_none'),
                      label: AppTexts.eventRepeatNone,
                      selected: current == null,
                      onTap: () => _setFreq(null),
                    ),
                    for (final RepeatFreq freq in RepeatFreq.values)
                      _Option(
                        key: Key('repeat_${freq.name}'),
                        label: RepeatField.freqLabel(freq),
                        selected: current?.freq == freq,
                        onTap: () => _setFreq(freq),
                      ),
                  ],
                ),
                if (current != null &&
                    current.freq == RepeatFreq.weekly) ...<Widget>[
                  SizedBox(height: space.md),
                  Text(AppTexts.repeatOnLabel, style: text.small),
                  SizedBox(height: space.xs),
                  _days(current),
                ],
                if (current != null) ...<Widget>[
                  SizedBox(height: space.md),
                  Text(AppTexts.repeatEndLabel, style: text.small),
                  SizedBox(height: space.xs),
                  _Group(
                    children: <Widget>[
                      _Option(
                        key: const Key('repeat_end_never'),
                        label: AppTexts.repeatEndNever,
                        selected: !current.isBounded,
                        onTap: () => _setEnd(current),
                      ),
                      _Option(
                        key: const Key('repeat_end_date'),
                        label: AppTexts.repeatEndDate,
                        selected: until != null,
                        chevron: true,
                        onTap: () => _setEnd(
                          current,
                          until: until ?? _defaultUntil(current),
                        ),
                      ),
                      _Option(
                        key: const Key('repeat_end_count'),
                        label: AppTexts.repeatEndCount,
                        selected: until == null && count != null,
                        onTap: () => _setEnd(
                          current,
                          count: count ?? AppConstants.repeatCountDefault,
                        ),
                      ),
                    ],
                  ),
                  if (until != null)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: space.sm),
                      child: TapShrink(
                        child: OutlinedButton.icon(
                          key: const Key('repeat_until'),
                          onPressed: () => _pickUntil(current),
                          icon: const Icon(RbIcons.calendar),
                          label: Text(
                            TaskLabels.formDate(
                              FloatingTime.formatDate(until),
                              now: widget.now,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (until == null && count != null)
                    StepperRow(
                      keyPrefix: 'repeat_count',
                      label: AppTexts.repeatCountLabel,
                      valueText: AppTexts.repeatCountValue(count),
                      onDecrease: () {
                        if (count > AppConstants.repeatCountMin) {
                          _setEnd(current, count: count - 1);
                        }
                      },
                      onIncrease: () {
                        if (count < AppConstants.repeatCountMax) {
                          _setEnd(current, count: count + 1);
                        }
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.screenPadding,
              vertical: space.sm,
            ),
            child: TapShrink(
              child: FilledButton(
                key: const Key('repeat_done'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(RbSize.touchTarget),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => Navigator.of(context).pop((rule: _rule)),
                child: const Text(AppTexts.repeatDone),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Tujuh lingkaran hari; tanpa pilihan, hari tanggal awal yang menyala.
  Widget _days(RepeatRule current) {
    final colors = context.rbColors;
    final Set<int> days = current.weekdays.isEmpty
        ? <int>{_first.weekday}
        : current.weekdays;

    return Row(
      children: <Widget>[
        for (int day = 1; day <= 7; day++)
          Expanded(
            child: Semantics(
              button: true,
              selected: days.contains(day),
              label: AppTexts.repeatWeekdayFull[day - 1],
              excludeSemantics: true,
              onTap: () => _toggleDay(current, days, day),
              child: InkResponse(
                key: Key('repeat_day_$day'),
                onTap: () => _toggleDay(current, days, day),
                child: SizedBox(
                  height: RbSize.touchTarget,
                  child: Center(
                    child: Container(
                      width: RbSize.circleButton,
                      height: RbSize.circleButton,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: days.contains(day)
                            ? colors.primary
                            : colors.pageBg,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          AppTexts.repeatWeekdayShort[day - 1],
                          style: context.rbText.caption.copyWith(
                            color: days.contains(day)
                                ? colors.onPrimary
                                : colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Kotak abu berisi deretan pilihan.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.rbColors.pageBg,
    borderRadius: RbRadius.card,
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

/// Baris pilihan: yang terpilih berlatar `soft` dan bercentang.
class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.chevron = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Panah pada pilihan yang membuka isian lanjutan.
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.soft : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            padding: EdgeInsets.symmetric(horizontal: context.rbSpace.md),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: context.rbText.body.copyWith(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected || chevron)
                  Icon(
                    selected ? RbIcons.check : RbIcons.chevronRight,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
