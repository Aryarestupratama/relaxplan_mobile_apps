import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';

/// Tujuh lingkaran hari "Sen" sampai "Min" dalam satu baris (mockup 9).
/// Hari yang dilewati berlatar lavender, bertepi tebal, dengan ikon centang
/// di atas namanya (makna tidak bergantung pada warna, RULE-P052).
///
/// Kunci tiap hari: `split_skip_<1..7>` (nomor hari ISO).
class SplitWeekdayRow extends StatelessWidget {
  const SplitWeekdayRow({
    super.key,
    required this.skipped,
    required this.onToggle,
  });

  /// Nomor hari ISO yang dilewati.
  final Set<int> skipped;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int day = 1; day <= SplitLabels.shortDays.length; day++)
          Expanded(
            child: _DayCell(
              key: Key('split_skip_$day'),
              label: SplitLabels.shortDays[day - 1],
              semanticsLabel: AppTexts.splitSkipDay(
                SplitLabels.fullDays[day - 1],
              ),
              selected: skipped.contains(day),
              onTap: () => onToggle(day),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticsLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Center(
            child: Container(
              width: RbSize.circleButton,
              height: RbSize.circleButton,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? colors.softLavender : null,
                border: Border.all(
                  color: selected ? colors.primary : colors.border,
                  width: selected
                      ? RbSize.borderWidthSelected
                      : RbSize.borderWidth,
                ),
              ),
              // Skala kecil bila teks sistem besar: lingkaran tetap 40dp.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (selected)
                      Icon(
                        RbIcons.check,
                        size: RbSize.iconTiny,
                        color: colors.primary,
                      ),
                    Text(
                      label,
                      style: text.small.copyWith(
                        color: colors.primary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
