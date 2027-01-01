import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/month_picker_button.dart';
import 'package:relaxplan/features/schedule/ui/schedule_view_switch.dart';

/// Judul bulan di kiri; "Hari ini" dan "Minggu | Bulan" di kanan. Memakai
/// Wrap agar teks besar turun baris.
class ScheduleHeaderRow extends StatelessWidget {
  const ScheduleHeaderRow({
    super.key,
    required this.label,
    required this.onPickDate,
    required this.current,
    this.today,
  });

  final String label;
  final VoidCallback onPickDate;
  final ScheduleView current;

  /// Tombol "Hari ini", bila hari terpilih bukan hari ini.
  final Widget? today;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final Widget? button = today;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: space.screenPadding,
        vertical: space.xs,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: space.xs,
        children: <Widget>[
          MonthPickerButton(label: label, onPressed: onPickDate),
          Wrap(
            spacing: space.xs,
            runSpacing: space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ?button,
              ScheduleViewSwitch(current: current),
            ],
          ),
        ],
      ),
    );
  }
}
