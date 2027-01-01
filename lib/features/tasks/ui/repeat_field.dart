import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/stepper_row.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Isian "Ulangi" pada formulir tugas dan acara (FR-P056): frekuensi, hari
/// (mingguan), dan akhir. Tampilan fungsional; desain final menunggu mockup.
class RepeatField extends StatelessWidget {
  const RepeatField({
    required this.rule,
    required this.start,
    required this.now,
    required this.onChanged,
    this.errorText,
    this.showLabel = true,
    super.key,
  });

  /// Null = tidak berulang.
  final RepeatRule? rule;

  /// Tanggal awal (`YYYY-MM-DD`).
  final String start;
  final DateTime now;
  final ValueChanged<RepeatRule?> onChanged;
  final String? errorText;
  final bool showLabel;

  /// Akhir berbentuk tanggal tidak boleh sebelum [start].
  static bool endsBeforeStart(RepeatRule? rule, String start) {
    final DateTime? until = rule?.until;
    return until != null && FloatingTime.formatDate(until).compareTo(start) < 0;
  }

  static String freqLabel(RepeatFreq freq) => switch (freq) {
    RepeatFreq.daily => AppTexts.repeatDaily,
    RepeatFreq.weekly => AppTexts.repeatWeekly,
    RepeatFreq.monthly => AppTexts.repeatMonthly,
    RepeatFreq.yearly => AppTexts.repeatYearly,
  };

  DateTime get _first => FloatingTime.parseDate(start) ?? now;

  void _setFreq(RepeatFreq? freq) {
    onChanged(
      freq == null
          ? null
          : RepeatRule(
              freq: freq,
              weekdays: rule?.weekdays ?? const <int>{},
              until: rule?.until,
              count: rule?.count,
            ),
    );
  }

  void _setEnd(RepeatRule current, {DateTime? until, int? count}) {
    onChanged(
      RepeatRule(
        freq: current.freq,
        weekdays: current.weekdays,
        until: until,
        count: count,
      ),
    );
  }

  /// Bawaan akhir tanggal: kemunculan kelima.
  DateTime _defaultUntil(RepeatRule current) => RepeatRule(
    freq: current.freq,
    weekdays: current.weekdays,
  ).occurrences(_first).elementAt(4);

  Future<void> _pickUntil(BuildContext context, RepeatRule current) async {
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
    if (picked != null) {
      _setEnd(
        current,
        until: DateTime.utc(picked.year, picked.month, picked.day),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final RepeatRule? current = rule;
    final DateTime? until = current?.until;
    final int? count = current?.count;
    final Set<int> days = current == null || current.weekdays.isEmpty
        ? <int>{_first.weekday}
        : current.weekdays;

    Widget chips(List<Widget> children) =>
        Wrap(spacing: space.sm, runSpacing: space.sm, children: children);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showLabel) Text(AppTexts.repeatLabel, style: text.small),
        chips(<Widget>[
          AppChip(
            key: const Key('repeat_none'),
            label: AppTexts.repeatNone,
            selected: current == null,
            onTap: () => _setFreq(null),
          ),
          for (final RepeatFreq freq in RepeatFreq.values)
            AppChip(
              key: Key('repeat_${freq.name}'),
              label: freqLabel(freq),
              selected: current?.freq == freq,
              onTap: () => _setFreq(freq),
            ),
        ]),
        if (current != null && current.freq == RepeatFreq.weekly) ...<Widget>[
          SizedBox(height: space.sm),
          Text(AppTexts.repeatDaysLabel, style: text.small),
          chips(<Widget>[
            for (int day = 1; day <= 7; day++)
              AppChip(
                key: Key('repeat_day_$day'),
                label: AppTexts.repeatWeekdayShort[day - 1],
                semanticsLabel: AppTexts.repeatWeekdayFull[day - 1],
                selected: days.contains(day),
                onTap: () => onChanged(
                  RepeatRule(
                    freq: current.freq,
                    weekdays: days.contains(day)
                        ? days.difference(<int>{day})
                        : days.union(<int>{day}),
                    until: until,
                    count: count,
                  ),
                ),
              ),
          ]),
        ],
        if (current != null) ...<Widget>[
          SizedBox(height: space.sm),
          Text(AppTexts.repeatEndLabel, style: text.small),
          chips(<Widget>[
            AppChip(
              key: const Key('repeat_end_never'),
              label: AppTexts.repeatEndNever,
              selected: !current.isBounded,
              onTap: () => _setEnd(current),
            ),
            AppChip(
              key: const Key('repeat_end_date'),
              label: AppTexts.repeatEndDate,
              selected: until != null,
              onTap: () =>
                  _setEnd(current, until: until ?? _defaultUntil(current)),
            ),
            AppChip(
              key: const Key('repeat_end_count'),
              label: AppTexts.repeatEndCount,
              selected: until == null && count != null,
              onTap: () => _setEnd(
                current,
                count: count ?? AppConstants.repeatCountDefault,
              ),
            ),
          ]),
          if (until != null)
            TapShrink(
              child: OutlinedButton.icon(
                key: const Key('repeat_until'),
                onPressed: () => _pickUntil(context, current),
                icon: const Icon(RbIcons.calendar),
                label: Text(
                  TaskLabels.formDate(FloatingTime.formatDate(until), now: now),
                ),
              ),
            )
          else if (count != null)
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
        if (errorText case final String error)
          Padding(
            padding: EdgeInsets.only(top: space.xs),
            child: Text(
              error,
              style: text.small.copyWith(color: colors.danger),
            ),
          ),
      ],
    );
  }
}
