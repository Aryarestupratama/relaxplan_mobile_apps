import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';

/// Pilihan "Jam belajar favorit" (SCR-P13, mockup 13): empat kartu dua
/// kolom. Mengetuk kartu yang sudah terpilih melepasnya (tanpa jam,
/// OQ-P80). Kunci kartu: `split_period_<kunci server>`.
class SplitPeriodGrid extends StatelessWidget {
  const SplitPeriodGrid({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final StudyPeriod? selected;
  final ValueChanged<StudyPeriod?> onChanged;

  static const List<StudyPeriod> _order = <StudyPeriod>[
    StudyPeriod.morning,
    StudyPeriod.noon,
    StudyPeriod.afternoon,
    StudyPeriod.evening,
  ];

  static String label(StudyPeriod period) => switch (period) {
    StudyPeriod.morning => AppTexts.splitPeriodMorning,
    StudyPeriod.noon => AppTexts.splitPeriodNoon,
    StudyPeriod.afternoon => AppTexts.splitPeriodAfternoon,
    StudyPeriod.evening => AppTexts.splitPeriodEvening,
  };

  static IconData icon(StudyPeriod period) => switch (period) {
    StudyPeriod.morning => RbIcons.sunrise,
    StudyPeriod.noon => RbIcons.periodNoon,
    StudyPeriod.afternoon => RbIcons.periodAfternoon,
    StudyPeriod.evening => RbIcons.sleep,
  };

  @override
  Widget build(BuildContext context) {
    final double gap = context.rbSpace.sm;
    return Column(
      children: <Widget>[
        for (int row = 0; row < _order.length; row += 2) ...<Widget>[
          if (row > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = row; i < row + 2; i++) ...<Widget>[
                  if (i > row) SizedBox(width: gap),
                  Expanded(
                    child: _PeriodCard(
                      key: Key('split_period_${_order[i].key}'),
                      period: _order[i],
                      selected: selected == _order[i],
                      onTap: () =>
                          onChanged(selected == _order[i] ? null : _order[i]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({
    super.key,
    required this.period,
    required this.selected,
    required this.onTap,
  });

  final StudyPeriod period;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String label = SplitPeriodGrid.label(period);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.softLavender : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: RbRadius.card,
          side: BorderSide(
            color: selected ? colors.primary : colors.border,
            width: selected ? RbSize.borderWidthSelected : RbSize.borderWidth,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: RbRadius.card),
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
                  Icon(
                    SplitPeriodGrid.icon(period),
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Text(
                      label,
                      style: text.small.copyWith(
                        color: colors.primary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pilihan "Ingatkan saya" (SCR-P13, mockup 13): tiga baris, satu pilihan
/// (centang di kanan; baris lain berlingkaran kosong). Mengetuk baris yang
/// terpilih melepasnya; tanpa pilihan, tugas hasil mengikuti pengingat
/// tenggat global (OQ-P80). Kunci baris: `split_remind_<menit>`.
class SplitReminderList extends StatelessWidget {
  const SplitReminderList({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// Selisih terpilih dalam menit sebelum jam selesai; kosong atau satu.
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  /// 30 menit, 1 jam, 1 hari sebelum.
  static const List<int> presets = <int>[30, 60, 1440];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final int minutes in presets)
          Padding(
            padding: EdgeInsets.only(
              bottom: minutes == presets.last ? 0 : context.rbSpace.sm,
            ),
            child: _ReminderRow(
              key: Key('split_remind_$minutes'),
              label: TaskReminderOptions.label(minutes),
              selected: selected.contains(minutes),
              onTap: () => onChanged(
                selected.contains(minutes) ? <int>{} : <int>{minutes},
              ),
            ),
          ),
      ],
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.softLavender : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: RbRadius.card,
          side: BorderSide(
            color: selected ? colors.primary : colors.border,
            width: selected ? RbSize.borderWidthSelected : RbSize.borderWidth,
          ),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: RbRadius.card),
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
                    child: Text(
                      label,
                      style: text.small.copyWith(
                        color: colors.primary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    selected ? RbIcons.check : RbIcons.radioOff,
                    size: RbSize.iconSmall,
                    color: selected ? colors.primary : colors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
