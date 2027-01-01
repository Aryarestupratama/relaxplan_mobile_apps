import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu putih tanpa garis tepi (mockup 43 dan Rekap).
class StatsPanel extends StatelessWidget {
  const StatsPanel({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    borderColor: Colors.transparent,
    padding: padding,
    child: child,
  );
}

/// Pilihan berbentuk pil: terpilih lembut bergaris `primary`.
class StatsPill extends StatelessWidget {
  const StatsPill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.soft : colors.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: RbRadius.pill,
          side: BorderSide(
            color: selected ? colors.chartFills[1] : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.rbText.small.copyWith(color: colors.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pil Mingguan atau Bulanan (mockup Statistik dan Waktu fokus).
class StatsPeriodSwitch extends StatelessWidget {
  const StatsPeriodSwitch({
    required this.month,
    required this.onChanged,
    super.key,
  });

  final bool month;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget segment(bool value, String label) => Expanded(
      child: Semantics(
        selected: month == value,
        child: month == value
            ? FilledButton(
                onPressed: () => onChanged(value),
                child: Text(label),
              )
            : TextButton(onPressed: () => onChanged(value), child: Text(label)),
      ),
    );

    return Container(
      padding: EdgeInsets.all(context.rbSpace.xs),
      decoration: BoxDecoration(
        color: context.rbColors.card,
        borderRadius: RbRadius.pill,
      ),
      child: Row(
        children: <Widget>[
          segment(false, AppTexts.statsWeekly),
          segment(true, AppTexts.statsMonthly),
        ],
      ),
    );
  }
}
