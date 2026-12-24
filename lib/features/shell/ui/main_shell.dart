import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/events/ui/event_form_sheet.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/shell/state/nav_tab.dart';
import 'package:relaxplan/features/shell/ui/add_choice_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/app_bottom_nav_bar.dart';
import 'package:relaxplan/shared/widgets/app_nav_item.dart';

/// Kerangka layar utama dengan navigasi bawah (CMP-P06, OQ-DP2): Beranda,
/// Jadwal, "+" (Tambah tugas; di Jadwal memilih Tugas atau Acara; di tab Catatan
/// menjadi Tambah catatan), Fokus,
/// dan Catatan. Hanya rute tab yang
/// berada di dalam kerangka ini; layar lain (Detail tugas, Pengaturan,
/// Pencarian, Bagi dengan AI, dan seterusnya) dibuka di atasnya sehingga
/// bar tertutup.
///
/// [location] adalah jalur rute saat ini (tanpa kueri); tab yang cocok
/// ditandai aktif. Memilih tab memakai `go`, jadi tumpukan layar diganti.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const List<NavTab> _tabs = <NavTab>[
    NavTab.home,
    NavTab.schedule,
    NavTab.focus,
    NavTab.notes,
  ];

  static const List<AppNavItem> _items = <AppNavItem>[
    AppNavItem(id: 'home', icon: RbIcons.navHome, label: AppTexts.navHome),
    AppNavItem(
      id: 'schedule',
      icon: RbIcons.navSchedule,
      label: AppTexts.navSchedule,
    ),
    AppNavItem(id: 'focus', icon: RbIcons.navFocus, label: AppTexts.navFocus),
    AppNavItem(id: 'notes', icon: RbIcons.navNotes, label: AppTexts.navNotes),
  ];

  Future<void> _addFromSchedule(BuildContext context) async {
    final AddChoice? choice = await showAddChoiceSheet(context);
    if (choice == null || !context.mounted) {
      return;
    }
    switch (choice) {
      case AddChoice.task:
        await openTaskForm(context);
      case AddChoice.event:
        await EventFormSheet.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final NavTab? current = NavTab.fromPath(location);
    final int? selected = current == null ? null : _tabs.indexOf(current);
    final bool onNotes = current == NavTab.notes;
    final bool onSchedule = current == NavTab.schedule;

    return Scaffold(
      // Layar di dalamnya mengatur sendiri ruang papan ketik.
      resizeToAvoidBottomInset: false,
      body: child,
      // Timer, istirahat, dan sesi dihentikan tampil tanpa bar
      // (mockup 23 sampai 27).
      // Controller hanya dibaca di tab Fokus.
      bottomNavigationBar: current != NavTab.focus
          ? _bar(context, selected, onNotes: onNotes, onSchedule: onSchedule)
          : Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                final bool hidden = ref.watch(
                  focusControllerProvider.select(
                    (FocusState s) => switch (s) {
                      FocusRunning() => true,
                      FocusSummary(:final result) =>
                        !result.isBreak && !result.completed,
                      FocusIdle() => false,
                    },
                  ),
                );
                return hidden
                    ? const SizedBox.shrink()
                    : _bar(
                        context,
                        selected,
                        onNotes: onNotes,
                        onSchedule: onSchedule,
                      );
              },
            ),
    );
  }

  Widget _bar(
    BuildContext context,
    int? selected, {
    required bool onNotes,
    required bool onSchedule,
  }) {
    return AppBottomNavBar(
      items: _items,
      selectedIndex: selected,
      onSelected: (int index) => context.go(_tabs[index].path),
      // Di tab Catatan, "+" menambah catatan; di Jadwal memilih tugas atau
      // acara; tab lain menambah tugas.
      onAdd: onNotes
          ? () => unawaited(context.push(AppRoutes.noteNew))
          : onSchedule
          ? () => unawaited(_addFromSchedule(context))
          : () => unawaited(openTaskForm(context)),
      addLabel: onNotes
          ? AppTexts.noteAdd
          : onSchedule
          ? AppTexts.addSheetTitle
          : AppTexts.addTask,
    );
  }
}
