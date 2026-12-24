import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/week_strip.dart';

/// Data satu tanggal pada [MonthGrid].
class MonthGridDay {
  const MonthGridDay({
    required this.dayNumber,
    required this.taskCount,
    required this.isToday,
    required this.isSelected,
    required this.hasConflict,
    required this.semanticsLabel,
    this.isOutside = false,
    this.dotColors = const <Color>[],
    this.hasEvent = false,
  });

  /// Warna titik per tugas (kategori); kosong memakai `primary`.
  final List<Color> dotColors;

  /// Ada acara; tampil sebagai belah ketupat bila tidak ada titik tugas.
  final bool hasEvent;

  /// Sel bulan lain (mis. 30 November di kisi Desember, mockup 14): angka
  /// abu-abu tanpa penanda, tidak bisa diketuk, dan tidak dibacakan.
  final bool isOutside;

  /// Angka tanggal, mis. "7".
  final String dayNumber;

  /// Jumlah tugas pada hari itu; dipakai untuk titik penanda.
  final int taskCount;
  final bool isToday;
  final bool isSelected;

  /// Ada blok waktu bertumpuk pada hari itu (FR-P022).
  final bool hasConflict;

  /// Label pembaca layar lengkap, mis. "Senin, 7 Desember, 3 tugas".
  final String semanticsLabel;
}

/// Kisi bulan (SCR-P25): baris nama hari lalu satu baris per minggu, tujuh
/// sel per baris. Sel kosong (null) adalah pengisi bulan lain. Gaya sel
/// mengikuti [WeekStrip] (hari ini = `soft` dan tebal, terpilih =
/// `primary`, titik penanda maks. 3). Hari yang punya blok bertumpuk
/// ditandai ikon jam berwarna `warning` (bukan merah) dan label pembaca
/// layar; makna tidak bergantung pada warna (RULE-P052).
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.weekdayLabels,
    required this.weeks,
    required this.onSelected,
  });

  /// Tujuh nama hari singkat, Senin dulu.
  final List<String> weekdayLabels;

  /// Satu daftar tujuh sel per minggu.
  final List<List<MonthGridDay?>> weeks;

  /// Dipanggil dengan indeks minggu dan indeks hari pada minggu itu.
  final void Function(int week, int day) onSelected;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.xs),
      child: Column(
        children: <Widget>[
          // Nama hari hanya penanda visual; tiap sel punya label lengkap.
          ExcludeSemantics(
            child: Row(
              children: <Widget>[
                for (final String label in weekdayLabels)
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label, style: text.caption),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: space.xs),
          for (int w = 0; w < weeks.length; w++)
            Row(
              children: <Widget>[
                for (int d = 0; d < weeks[w].length; d++)
                  Expanded(
                    child: _MonthCell(
                      key: Key('month_day_${w}_$d'),
                      day: weeks[w][d],
                      onTap: () => onSelected(w, d),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({super.key, required this.day, required this.onTap});

  final MonthGridDay? day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonthGridDay? data = day;
    if (data == null) {
      return const SizedBox(height: RbSize.touchTarget);
    }
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    if (data.isOutside) {
      return ExcludeSemantics(
        child: SizedBox(
          height: RbSize.touchTarget,
          child: Center(
            child: Text(
              data.dayNumber,
              style: text.body.copyWith(color: colors.textSecondary),
            ),
          ),
        ),
      );
    }
    final bool selected = data.isSelected;
    final Color? fill = selected
        ? colors.primary
        : (data.isToday ? colors.soft : null);
    final Color ink = selected ? colors.onPrimary : colors.primary;
    final FontWeight weight = (selected || data.isToday)
        ? FontWeight.w700
        : FontWeight.w500;
    final int dots = data.taskCount.clamp(0, WeekStrip.maxDots);

    return Semantics(
      button: true,
      selected: selected,
      label: data.semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.card,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                constraints: const BoxConstraints(
                  minWidth: RbSize.monthDayPill,
                  minHeight: RbSize.monthDayPill,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: RbRadius.pill,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    data.dayNumber,
                    style: text.body.copyWith(color: ink, fontWeight: weight),
                  ),
                ),
              ),
              SizedBox(
                height: RbSize.monthMarker,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < dots; i++)
                      Container(
                        width: RbSize.weekDot,
                        height: RbSize.weekDot,
                        margin: EdgeInsets.symmetric(horizontal: space.xs / 4),
                        decoration: BoxDecoration(
                          color: i < data.dotColors.length
                              ? data.dotColors[i]
                              : colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    // Penanda ada di bawah pil, jadi warnanya tidak
                    // ikut berubah saat terpilih.
                    if (dots == 0 && data.hasEvent)
                      Transform.rotate(
                        angle: math.pi / 4,
                        child: Container(
                          width: RbSize.weekDot,
                          height: RbSize.weekDot,
                          color: colors.primary,
                        ),
                      ),
                    if (data.hasConflict) ...<Widget>[
                      SizedBox(width: space.xs / 2),
                      Icon(
                        RbIcons.clock,
                        size: RbSize.monthMarker,
                        color: colors.warning,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
