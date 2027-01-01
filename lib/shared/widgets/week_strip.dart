import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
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
class WeekStrip extends StatefulWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.onSelected,
    this.onPrevious,
    this.onNext,
    this.weekStart,
  });

  /// Hari pertama minggu yang tampil; bila berubah, minggu baru bergeser masuk.
  final DateTime? weekStart;

  final List<WeekStripDay> days;
  final ValueChanged<int> onSelected;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Jumlah titik penanda paling banyak.
  static const int maxDots = 3;

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  double _drag = 0;
  double _direction = 1;

  @override
  void didUpdateWidget(WeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    final DateTime? before = oldWidget.weekStart;
    final DateTime? now = widget.weekStart;
    if (before != null && now != null && before != now) {
      _direction = now.isAfter(before) ? 1 : -1;
    }
  }

  void _endDrag(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    final double far = (context.size?.width ?? 360) / 4;
    final double moved = _drag;
    setState(() => _drag = 0);
    if (velocity < 0 || (velocity == 0 && moved < -far)) {
      widget.onNext?.call();
    } else if (velocity > 0 || (velocity == 0 && moved > far)) {
      widget.onPrevious?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final VoidCallback? previous = widget.onPrevious;
    final VoidCallback? next = widget.onNext;
    final Map<CustomSemanticsAction, VoidCallback> actions =
        <CustomSemanticsAction, VoidCallback>{
          const CustomSemanticsAction(label: AppTexts.weekPrevious): ?previous,
          const CustomSemanticsAction(label: AppTexts.weekNext): ?next,
        };
    final ValueKey<DateTime?> page = ValueKey<DateTime?>(widget.weekStart);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onHorizontalDragUpdate: (DragUpdateDetails d) =>
          setState(() => _drag += d.delta.dx),
      onHorizontalDragCancel: () => setState(() => _drag = 0),
      onHorizontalDragEnd: _endDrag,
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: RbMotion.resolve(context, RbMotion.screen),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final double side = child.key == page ? _direction : -_direction;
            return SlideTransition(
              position: Tween<Offset>(
                begin: Offset(side, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: Transform.translate(
            key: page,
            offset: Offset(_drag, 0),
            child: _week(context, actions),
          ),
        ),
      ),
    );
  }

  Widget _week(
    BuildContext context,
    Map<CustomSemanticsAction, VoidCallback> actions,
  ) {
    final List<WeekStripDay> days = widget.days;
    final int selected = days.indexWhere((WeekStripDay d) => d.isSelected);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rbSpace.xs),
      child: Stack(
        children: <Widget>[
          if (selected >= 0 && days.length > 1)
            Positioned.fill(
              child: AnimatedAlign(
                duration: RbMotion.resolve(context, RbMotion.screen),
                curve: RbMotion.appear,
                alignment: Alignment(-1 + 2 * selected / (days.length - 1), 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / days.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.rbColors.primary,
                      borderRadius: RbRadius.card,
                    ),
                  ),
                ),
              ),
            ),
          Row(
            children: <Widget>[
              for (int i = 0; i < days.length; i++)
                Expanded(
                  child: _DayCell(
                    key: Key('week_day_$i'),
                    day: days[i],
                    actions: actions,
                    onTap: () => widget.onSelected(i),
                  ),
                ),
            ],
          ),
        ],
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
    final Color? fill = !selected && day.isToday ? colors.soft : null;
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
              // Warna teks ikut memudar agar tidak mendahului pil yang meluncur.
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: selected ? ink : text.caption.color),
                duration: RbMotion.resolve(context, RbMotion.screen),
                builder: (BuildContext context, Color? shown, Widget? _) =>
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            day.weekdayLabel,
                            style: text.caption.copyWith(
                              color: shown,
                              fontWeight: weight,
                            ),
                          ),
                        ),
                        SizedBox(height: space.xs),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            day.dayNumber,
                            style: text.body.copyWith(
                              color: shown,
                              fontWeight: weight,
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
      ),
    );
  }
}
