import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/features/notes/ui/tracker_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu "Minggu ini" (mockup 24 dan 35; hari ini bertepi tebal): rentang minggu, tujuh hari dengan centang
/// pada hari belajar, dan ringkasan. Hari yang tidak dipakai belajar tidak
/// diberi tanda apa pun (FR-P031, RULE-P046).
class StudyWeekCard extends StatelessWidget {
  const StudyWeekCard({super.key, required this.tracker});

  final StudyTracker tracker;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int studied = tracker.studiedDays;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: space.sm,
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(AppTexts.trackerWeekTitle, style: text.h3),
                ),
              ),
              Text(
                TrackerLabels.weekRange(tracker.weekStart, tracker.weekEnd),
                style: text.small.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
          SizedBox(height: space.md),
          Row(
            children: <Widget>[
              for (final StudyDay day in tracker.days)
                Expanded(child: _DayCell(day: day)),
            ],
          ),
          SizedBox(height: space.md),
          Text(
            studied == 0
                ? AppTexts.trackerDaysNone
                : AppTexts.trackerDaysSummary(studied),
            style: text.small.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day});

  final StudyDay day;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime date = FloatingTime.parseDate(day.date) ?? DateTime.now();
    final Color background = day.isToday || day.studied
        ? colors.softLavender
        : colors.card;
    return Semantics(
      label: AppTexts.trackerDaySemantics(
        TrackerLabels.fullDate(date),
        studied: day.studied,
      ),
      excludeSemantics: true,
      child: Column(
        children: <Widget>[
          Text(
            TrackerLabels.weekday(date),
            style: text.caption.copyWith(
              color: day.isToday ? colors.primary : colors.textSecondary,
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          SizedBox(height: space.xs),
          Container(
            width: RbSize.trackerDayCircle,
            height: RbSize.trackerDayCircle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: background,
              border: Border.all(
                color: day.isToday
                    ? colors.primary
                    : day.studied
                    ? background
                    : colors.border,
                width: day.isToday
                    ? RbSize.borderWidthSelected
                    : RbSize.borderWidth,
              ),
            ),
            child: day.studied
                ? Icon(
                    RbIcons.check,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  )
                : Text(
                    '${date.day}',
                    style: text.small.copyWith(
                      color: day.isToday
                          ? colors.primary
                          : colors.textSecondary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
