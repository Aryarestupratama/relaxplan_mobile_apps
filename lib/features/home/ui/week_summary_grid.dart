import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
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
    final space = context.rbSpace;
    final int? sleep = summary.averageSleepMinutes;
    const String none = AppTexts.homeWeekNone;

    Widget row(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: a),
          SizedBox(width: space.sm),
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
            background: colors.softMint,
            value: summary.focusSeconds < 60
                ? none
                : AppTexts.homeWeekDuration(summary.focusSeconds ~/ 60),
          ),
          _Cell(
            icon: RbIcons.sleep,
            label: AppTexts.homeWeekSleep,
            background: colors.softSky,
            value: sleep == null ? none : AppTexts.homeWeekDuration(sleep),
          ),
        ),
        SizedBox(height: space.sm),
        row(
          _Cell(
            icon: RbIcons.check,
            label: AppTexts.homeWeekDone,
            background: colors.surfaceAlt,
            compact: true,
            value: summary.done == 0 ? none : '${summary.done}',
          ),
          _Cell(
            icon: RbIcons.navNotes,
            label: AppTexts.navNotes,
            background: colors.surfaceAlt,
            compact: true,
            value: summary.notes == 0 ? none : '${summary.notes}',
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.icon,
    required this.label,
    required this.value,
    required this.background,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color background;

  /// Satu baris: ikon, label, angka di kanan.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Widget mark = Icon(
      icon,
      size: RbSize.iconSmall,
      color: colors.primary,
    );

    return MergeSemantics(
      child: Container(
        padding: EdgeInsets.all(space.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: RbRadius.bubble,
        ),
        child: compact
            ? Row(
                children: <Widget>[
                  mark,
                  SizedBox(width: space.sm),
                  Expanded(child: Text(label, style: text.small)),
                  Text(value, style: text.h3),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  mark,
                  SizedBox(height: space.md),
                  Text(value, style: text.h2),
                  Text(label, style: text.caption),
                ],
              ),
      ),
    );
  }
}
