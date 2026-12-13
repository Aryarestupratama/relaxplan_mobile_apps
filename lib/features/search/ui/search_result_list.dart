import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';

/// Daftar hasil pencarian: jumlah, tugas belum selesai, lalu yang selesai.
/// Grup Selesai tidak dilipat agar hasil yang cocok tidak tersembunyi.
class SearchResultList extends ConsumerWidget {
  const SearchResultList({super.key, required this.model});

  final TaskListModel model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );

    Widget header(String title) => Padding(
      padding: EdgeInsets.only(bottom: space.sm),
      child: Semantics(header: true, child: Text(title, style: text.h3)),
    );

    Widget card(Task task) {
      final String? categoryId = task.categoryId;
      return Padding(
        key: ValueKey<String>(task.id),
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: TaskCard(
          task: task,
          category: categoryId == null ? null : categories[categoryId],
          clock: clock,
          now: now,
          onToggleDone: () => toggleTaskDone(context, ref, task),
          subtaskProgress: progress[task.id],
          onOpen: () => context.push(AppRoutes.taskDetailPath(task.id)),
          onReschedule: () => openTaskForm(context, task: task),
        ),
      );
    }

    // Judul bagian berupa teks, tugas berupa baris; kartu dibangun hanya
    // saat mendekati layar.
    final List<Object> rows = <Object>[
      if (model.active.isNotEmpty) ...<Object>[
        AppTexts.sectionActive,
        ...model.active,
      ],
      if (model.done.isNotEmpty) ...<Object>[
        AppTexts.sectionDone(model.done.length),
        ...model.done,
      ],
    ];

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.xxxl,
      ),
      itemCount: rows.length + 1,
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Padding(
            padding: EdgeInsets.only(bottom: space.md),
            child: Semantics(
              liveRegion: true,
              child: Text(
                AppTexts.searchResultCount(
                  model.active.length + model.done.length,
                ),
                style: text.small,
              ),
            ),
          );
        }
        final Object row = rows[index - 1];
        return row is Task ? card(row) : header('$row');
      },
    );
  }
}
