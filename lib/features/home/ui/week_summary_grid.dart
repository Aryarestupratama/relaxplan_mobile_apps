import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/home/state/home_week_summary.dart';

/// "Ringkasan minggu ini" (mockup 8 dan 9): empat angka dalam petak 2x2
/// bergaris. Angka yang belum ada tampil "–", tanpa penilaian.
class WeekSummaryGrid extends StatelessWidget {
  const WeekSummaryGrid({super.key, required this.summary});

  final HomeWeekSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final BorderSide line = BorderSide(
      color: colors.border,
      width: RbSize.borderWidth,
    );
    final int? sleep = summary.averageSleepMinutes;
    const String none = AppTexts.homeWeekNone;

    Widget row(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border(right: line)),
              child: a,
            ),
          ),
          Expanded(child: b),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        row(
          _Cell(
            icon: RbIcons.focus,
            label: AppTexts.navFocus,
            value: summary.focusSeconds < 60
                ? none
                : AppTexts.homeWeekDuration(summary.focusSeconds ~/ 60),
          ),
          _Cell(
            icon: RbIcons.sleep,
            label: AppTexts.homeWeekSleep,
            value: sleep == null ? none : AppTexts.homeWeekDuration(sleep),
          ),
        ),
        Divider(height: RbSize.borderWidth, color: colors.border),
        row(
          _Cell(
            icon: RbIcons.check,
            label: AppTexts.homeWeekDone,
            value: summary.done == 0 ? none : '${summary.done}',
          ),
          _Cell(
            icon: RbIcons.navNotes,
            label: AppTexts.navNotes,
            value: summary.notes == 0 ? none : '${summary.notes}',
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.all(space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: RbSize.iconSmall, color: colors.primary),
            SizedBox(height: space.xs),
            Text(value, style: text.h2),
            Text(label, style: text.caption),
          ],
        ),
      ),
    );
  }
}
