import 'package:flutter/material.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/month_screen.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';
import 'package:relaxplan/features/schedule/ui/week_screen.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

/// Tab Jadwal (OQ-DP2): memilih tampilan menurut parameter rute `view`
/// (SCR-P26). [ScheduleView.week] membuka Jadwal minggu (SCR-P24, bawaan);
/// [ScheduleView.month] membuka Jadwal bulan (SCR-P25); [ScheduleView.list]
/// membuka daftar tugas (SCR-P12). Bila [categoryId]
/// diberikan (dari ubin kategori di Beranda), yang tampil selalu daftar
/// tugas kategori itu tanpa pemilih tampilan.
class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({
    super.key,
    this.view = ScheduleView.week,
    this.categoryId,
  });

  final ScheduleView view;
  final String? categoryId;

  @override
  Widget build(BuildContext context) {
    if (categoryId != null) {
      return TasksScreen(categoryId: categoryId);
    }
    switch (view) {
      case ScheduleView.week:
        return const WeekScreen();
      case ScheduleView.month:
        return const MonthScreen();
      case ScheduleView.list:
        return const TasksScreen(
          extraActions: <Widget>[ViewPickerButton(current: ScheduleView.list)],
        );
    }
  }
}
