import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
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
    this.check = false,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Tanda centang pada pilihan terpilih (chip tanggal tidur).
  final bool check;

  Widget _text(BuildContext context) => Text(
    label,
    textAlign: TextAlign.center,
    style: context.rbText.small.copyWith(color: context.rbColors.primary),
  );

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
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.rbSpace.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: context.rbSpace.xs,
                children: <Widget>[
                  if (check && selected)
                    Icon(
                      RbIcons.check,
                      size: RbSize.iconStatus,
                      color: colors.primary,
                    ),
                  if (check)
                    _text(context)
                  else
                    Flexible(child: _text(context)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pil Mingguan atau Bulanan; penanda aktif bergeser.
class StatsPeriodSwitch extends StatelessWidget {
  const StatsPeriodSwitch({
    required this.month,
    required this.onChanged,
    this.weekKey,
    this.monthKey,
    super.key,
  });

  final bool month;
  final ValueChanged<bool> onChanged;
  final Key? weekKey;
  final Key? monthKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final Duration duration = RbMotion.resolve(context, RbMotion.normal);

    Widget segment(bool value, String label, Key? key) => Expanded(
      child: Semantics(
        selected: month == value,
        child: TextButton(
          key: key,
          style: TextButton.styleFrom(
            foregroundColor: month == value ? colors.onPrimary : colors.primary,
            minimumSize: const Size.fromHeight(RbSize.touchTarget),
          ),
          onPressed: () => onChanged(value),
          child: Text(label),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(context.rbSpace.xs),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: RbRadius.pill,
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AnimatedAlign(
              alignment: month ? Alignment.centerRight : Alignment.centerLeft,
              duration: duration,
              curve: RbMotion.appear,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: RbRadius.pill,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              segment(false, AppTexts.statsWeekly, weekKey),
              segment(true, AppTexts.statsMonthly, monthKey),
            ],
          ),
        ],
      ),
    );
  }
}
