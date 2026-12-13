import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/search/ui/search_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';

/// Layar Tugas (SCR-P12, tampilan Daftar): tugas belum selesai di atas dan
/// grup "Selesai" yang terlipat. Mengetuk kartu membuka Detail tugas
/// (SCR-P11). Semua data dibaca dari basis data lokal, jadi layar bekerja
/// penuh tanpa internet (FR-P004, FR-P019).
///
/// Bila [categoryId] diberikan (dari ubin kategori di Beranda), daftar hanya
/// memuat tugas kategori itu dan judulnya memakai nama kategori.
class TasksScreen extends ConsumerWidget {
  const TasksScreen({
    super.key,
    this.categoryId,
    this.extraActions = const <Widget>[],
  });

  final String? categoryId;

  /// Aksi tambahan di bar atas setelah pencarian (mis. "Pilih tampilan"
  /// saat layar ini menjadi tampilan Daftar di tab Jadwal, TASK-P073).
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;
    final String? filterId = categoryId;
    final AsyncValue<TaskListModel> list = filterId == null
        ? ref.watch(taskListProvider)
        : ref.watch(categoryTaskListProvider(filterId));
    final Category? filter = filterId == null
        ? null
        : ref.watch(categoryMapProvider)[filterId];

    return Scaffold(
      appBar: AppBar(
        // Sebagai tab Jadwal tidak ada layar di bawahnya, jadi tombol
        // kembali hanya tampil bila layar dibuka di atas layar lain.
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                tooltip: AppTexts.back,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(RbIcons.back, color: context.rbColors.primary),
              )
            : null,
        title: Semantics(
          header: true,
          child: Text(filter?.name ?? AppTexts.tasksTitle),
        ),
        actions: <Widget>[const SearchButton(), ...extraActions],
      ),
      body: list.when(
        // Data lokal tampil seketika; tidak ada spinner penuh layar
        // (Design bagian 4).
        loading: () => const SizedBox.shrink(),
        error: (Object error, StackTrace stackTrace) => Padding(
          padding: EdgeInsets.all(space.screenPadding),
          child: ErrorAlert(
            icon: RbIcons.errorField,
            message: AppTexts.errorGeneric,
            onRetry: () => ref.invalidate(tasksProvider),
          ),
        ),
        data: (TaskListModel model) {
          if (model.isEmpty) {
            return Center(
              child: EmptyState(
                icon: RbIcons.tasksEmpty,
                title: AppTexts.tasksEmptyTitle,
                message: AppTexts.tasksEmptyMessage,
                actionLabel: AppTexts.addTask,
                onAction: () => openTaskForm(context),
              ),
            );
          }
          return _TaskList(model: model);
        },
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.model});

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

    Widget card(Task task) {
      final String? categoryId = task.categoryId;
      return Padding(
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

    return ListView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.xl,
      ),
      children: <Widget>[
        if (model.active.isNotEmpty) ...<Widget>[
          Padding(
            padding: EdgeInsets.only(bottom: space.sm),
            child: Semantics(
              header: true,
              child: Text(AppTexts.sectionActive, style: text.h3),
            ),
          ),
          for (final Task task in model.active) card(task),
        ],
        if (model.done.isNotEmpty)
          _DoneGroup(
            count: model.done.length,
            children: <Widget>[for (final Task task in model.done) card(task)],
          ),
      ],
    );
  }
}

/// Grup "Selesai" yang terlipat bawaan (FR-P008).
class _DoneGroup extends StatefulWidget {
  const _DoneGroup({required this.count, required this.children});

  final int count;
  final List<Widget> children;

  @override
  State<_DoneGroup> createState() => _DoneGroupState();
}

class _DoneGroupState extends State<_DoneGroup> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final String title = AppTexts.sectionDone(widget.count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          button: true,
          expanded: _expanded,
          label: title,
          excludeSemantics: true,
          onTap: () => setState(() => _expanded = !_expanded),
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(title, style: context.rbText.h3)),
                  Icon(
                    _expanded ? RbIcons.collapse : RbIcons.expand,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...<Widget>[
          SizedBox(height: context.rbSpace.sm),
          ...widget.children,
        ],
      ],
    );
  }
}
