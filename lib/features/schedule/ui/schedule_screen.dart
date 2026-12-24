import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/eisenhower/ui/eisenhower_screen.dart';
import 'package:relaxplan/features/kanban/ui/kanban_screen.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/month_screen.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';
import 'package:relaxplan/features/schedule/ui/week_screen.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/ui/tasks_screen.dart';

/// Tab Jadwal (OQ-DP2): memilih tampilan menurut parameter rute `view`
/// (SCR-P26). [ScheduleView.week] membuka Jadwal minggu (SCR-P24);
/// [ScheduleView.month] membuka Jadwal bulan (SCR-P25); [ScheduleView.list]
/// membuka daftar tugas (SCR-P12). Bila [view] kosong (tab dibuka tanpa
/// pilihan), yang tampil mengikuti "Tampilan jadwal" di Pengaturan
/// (`default_view`, TASK-P135): Minggu (bawaan), Eisenhower, atau Kanban.
/// Bila [categoryId] diberikan (dari ubin kategori di Beranda), yang tampil
/// selalu daftar tugas kategori itu tanpa pemilih tampilan.
class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key, this.view, this.categoryId});

  final ScheduleView? view;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (categoryId != null) {
      return TasksScreen(categoryId: categoryId);
    }
    final ScheduleView? chosen = view;
    if (chosen == null) {
      final String start = SettingsChoices.normalizeDefaultView(
        ref.watch(settingsProvider).value?.defaultView,
      );
      if (start == SettingsChoices.viewMatrix) {
        return const EisenhowerScreen();
      }
      if (start == SettingsChoices.viewKanban) {
        return const KanbanScreen();
      }
      return const WeekScreen();
    }
    switch (chosen) {
      case ScheduleView.week:
        return const WeekScreen();
      case ScheduleView.month:
        return const MonthScreen();
      case ScheduleView.list:
        return const TasksScreen(
          extraActions: <Widget>[
            ViewPickerButton(current: ScheduleView.list, plain: true),
          ],
        );
    }
  }
}
