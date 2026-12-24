import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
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
    this.dotColors = const <Color>[],
  });

  /// Warna titik per tugas (kategori); kosong memakai `primary`.
  final List<Color> dotColors;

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

/// Baris tujuh tanggal (CMP-P19, mockup 13): tiap hari satu kolom berisi
/// nama hari, angka, dan titik penanda (maks. 3). Seluruh kolom berlatar
/// `soft` untuk hari ini dan `primary` untuk hari terpilih. Makna
/// tidak bergantung pada warna: tebal, label pembaca layar, dan jumlah titik.
///
/// Geser mendatar memanggil [onPrevious] atau [onNext]; keduanya juga
/// tersedia sebagai aksi pembaca layar pada tiap hari.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.onSelected,
    this.onPrevious,
    this.onNext,
  });

  final List<WeekStripDay> days;
  final ValueChanged<int> onSelected;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Jumlah titik penanda paling banyak.
  static const int maxDots = 3;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? previous = onPrevious;
    final VoidCallback? next = onNext;
    final Map<CustomSemanticsAction, VoidCallback> actions =
        <CustomSemanticsAction, VoidCallback>{
          const CustomSemanticsAction(label: AppTexts.weekPrevious): ?previous,
          const CustomSemanticsAction(label: AppTexts.weekNext): ?next,
        };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Gerak geser tidak dibacakan; aksi pembaca layar ada di tiap hari.
      excludeFromSemantics: true,
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity < 0) {
          next?.call();
        } else if (velocity > 0) {
          previous?.call();
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.rbSpace.xs),
        child: Row(
          children: <Widget>[
            for (int i = 0; i < days.length; i++)
              Expanded(
                child: _DayCell(
                  key: Key('week_day_$i'),
                  day: days[i],
                  actions: actions,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.actions,
    required this.onTap,
  });

  final WeekStripDay day;
  final Map<CustomSemanticsAction, VoidCallback> actions;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool selected = day.isSelected;
    final Color? fill = selected
        ? colors.primary
        : (day.isToday ? colors.soft : null);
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
      customSemanticsActions: actions.isEmpty ? null : actions,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.card,
        // Ink: riak tetap terlihat di atas latar kolom.
        child: Ink(
          decoration: BoxDecoration(color: fill, borderRadius: RbRadius.card),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: space.sm),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      day.weekdayLabel,
                      style: text.caption.copyWith(
                        color: selected ? ink : null,
                        fontWeight: weight,
                      ),
                    ),
                  ),
                  SizedBox(height: space.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      day.dayNumber,
                      style: text.body.copyWith(color: ink, fontWeight: weight),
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
                              color: selected
                                  ? colors.onPrimary
                                  : (i < day.dotColors.length
                                        ? day.dotColors[i]
                                        : colors.primary),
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
      ),
    );
  }
}
