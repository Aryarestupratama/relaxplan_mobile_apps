import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Data satu tanggal pada [WeekStrip].
class WeekStripDay {
  const WeekStripDay({
    required this.weekdayLabel,
    required this.dayNumber,
    required this.taskCount,
    required this.isToday,
    required this.isSelected,
    required this.semanticsLabel,
  });

  /// Nama hari singkat, mis. "Sen".
  final String weekdayLabel;

  /// Angka tanggal, mis. "7".
  final String dayNumber;

  /// Jumlah tugas pada hari itu; dipakai untuk titik penanda.
  final int taskCount;
  final bool isToday;
  final bool isSelected;

  /// Label pembaca layar lengkap, mis. "Senin, 7 Desember, 3 tugas".
  final String semanticsLabel;
}

/// Baris tujuh tanggal (CMP-P19): hari ini = `softLavender` dan tebal,
/// terpilih = `primary` dan teks putih; di bawahnya titik penanda (maks. 3)
/// dan teks tersembunyi jumlah tugas. Makna tidak bergantung pada warna:
/// tebal, label pembaca layar, dan jumlah titik.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.days, required this.onSelected});

  final List<WeekStripDay> days;
  final ValueChanged<int> onSelected;

  /// Jumlah titik penanda paling banyak.
  static const int maxDots = 3;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rbSpace.xs),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < days.length; i++)
            Expanded(
              child: _DayCell(
                key: Key('week_day_$i'),
                day: days[i],
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({super.key, required this.day, required this.onTap});

  final WeekStripDay day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool selected = day.isSelected;
    final Color? fill = selected
        ? colors.primary
        : (day.isToday ? colors.softLavender : null);
    final Color ink = selected ? colors.onPrimary : colors.primary;
    final FontWeight weight = (selected || day.isToday)
        ? FontWeight.w700
        : FontWeight.w500;
    final int dots = day.taskCount.clamp(0, WeekStrip.maxDots);

    return Semantics(
      button: true,
      selected: selected,
      label: day.semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.card,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: space.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    day.weekdayLabel,
                    style: text.caption.copyWith(fontWeight: weight),
                  ),
                ),
                SizedBox(height: space.xs),
                Container(
                  constraints: const BoxConstraints(
                    minWidth: RbSize.weekDayPill,
                    minHeight: RbSize.weekDayPill,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: RbRadius.pill,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      day.dayNumber,
                      style: text.body.copyWith(color: ink, fontWeight: weight),
                    ),
                  ),
                ),
                SizedBox(height: space.xs),
                SizedBox(
                  height: RbSize.weekDot,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < dots; i++)
                        Container(
                          width: RbSize.weekDot,
                          height: RbSize.weekDot,
                          margin: EdgeInsets.symmetric(
                            horizontal: space.xs / 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.brandSoft,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
