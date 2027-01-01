import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/schedule/ui/search_action_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_screen.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_row.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';
import 'package:relaxplan/shared/widgets/task_group_card.dart';

/// Layar Tugas (SCR-P12, tampilan Daftar): tugas dikelompokkan menurut waktu,
/// dengan filter kategori dan status (Selesai disembunyikan bawaannya). Mengetuk kartu membuka Detail tugas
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
        centerTitle: false,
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
          child: Text(filter?.name ?? AppTexts.listTitle),
        ),
        actions: <Widget>[
          const SearchActionButton(),
          ...extraActions,
          const InboxBellButton(),
        ],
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
          return _TaskList(model: model, showCategories: filterId == null);
        },
      ),
    );
  }
}

class _TaskList extends ConsumerStatefulWidget {
  const _TaskList({required this.model, required this.showCategories});

  final TaskListModel model;
  final bool showCategories;

  @override
  ConsumerState<_TaskList> createState() => _TaskListState();
}

class _TaskListState extends ConsumerState<_TaskList> {
  String? _categoryId;
  Set<int> _statuses = <int>{TaskStatus.todo, TaskStatus.doing};

  Future<void> _openFilter(List<Task> tasks) async {
    final Set<int>? chosen = await showAppDialog<Set<int>>(
      context: context,
      builder: (_) => _StatusFilterDialog(
        initial: _statuses,
        counts: <int, int>{
          for (final int s in _StatusFilterDialog.labels.keys)
            s: tasks.where((Task t) => t.status == s).length,
        },
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _statuses = chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );
    final String today = clock.displayDate(now);
    final String tomorrow = clock.displayDate(now.add(const Duration(days: 1)));

    final List<Task> scoped =
        <Task>[...widget.model.active, ...widget.model.done]
            .where(
              (Task t) => _categoryId == null || t.categoryId == _categoryId,
            )
            .toList();

    String group(Task t) {
      final String? due = t.dueDate;
      if (t.status == TaskStatus.done) {
        return AppTexts.kanbanDone;
      }
      if (TaskLabels.taskOverdue(t, clock: clock, now: now) != null) {
        return AppTexts.listGroupOverdue;
      }
      if (due == null) {
        return AppTexts.listGroupNoDue;
      }
      if (due == today) {
        return AppTexts.listGroupToday;
      }
      return due == tomorrow
          ? AppTexts.listGroupTomorrow
          : AppTexts.listGroupLater;
    }

    // Urutan model sudah menurut tenggat; grup hanya menyaringnya.
    final List<Task> shown = scoped
        .where((Task t) => _statuses.contains(t.status))
        .toList();
    const List<String> order = <String>[
      AppTexts.listGroupOverdue,
      AppTexts.listGroupToday,
      AppTexts.listGroupTomorrow,
      AppTexts.listGroupLater,
      AppTexts.listGroupNoDue,
      AppTexts.kanbanDone,
    ];

    Widget chip(String label, String? id) {
      final bool selected = _categoryId == id;
      return Padding(
        padding: EdgeInsets.only(right: space.sm),
        child: ChoiceChip(
          key: Key('list_category_${id ?? 'all'}'),
          label: Text(label),
          labelStyle: text.small.copyWith(
            color: selected ? colors.onPrimary : colors.text,
            fontWeight: FontWeight.w600,
          ),
          selected: selected,
          showCheckmark: false,
          shape: const StadiumBorder(),
          selectedColor: colors.primary,
          backgroundColor: colors.surfaceAlt,
          side: BorderSide.none,
          onSelected: (_) => setState(() => _categoryId = id),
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
        Row(
          children: <Widget>[
            Expanded(
              child: widget.showCategories
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          chip(AppTexts.homeCategoryAll, null),
                          for (final Category c in categories.values)
                            chip(c.name, c.id),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            IconButton(
              key: const Key('list_status_filter'),
              tooltip: AppTexts.listFilterOpen,
              onPressed: () => _openFilter(scoped),
              icon: const Icon(RbIcons.filter, size: RbSize.iconSmall),
            ),
          ],
        ),
        if (shown.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: space.xl),
            child: Text(
              AppTexts.listFilterEmpty,
              textAlign: TextAlign.center,
              style: text.small,
            ),
          ),
        for (final String name in order)
          if (shown.any((Task t) => group(t) == name)) ...<Widget>[
            Padding(
              padding: EdgeInsets.only(top: space.md, bottom: space.sm),
              child: Semantics(
                header: true,
                child: Text(name, style: text.caption),
              ),
            ),
            TaskGroupCard(
              children: <Widget>[
                for (final Task t in shown.where((Task t) => group(t) == name))
                  OpenContainer<void>(
                    key: ValueKey<String>(t.id),
                    tappable: false,
                    useRootNavigator: true,
                    transitionDuration: RbMotion.resolve(
                      context,
                      RbMotion.slow,
                    ),
                    closedElevation: 0,
                    closedShape: const RoundedRectangleBorder(),
                    closedColor: context.rbColors.card,
                    openColor: Theme.of(context).scaffoldBackgroundColor,
                    openBuilder: (BuildContext context, VoidCallback _) =>
                        TaskDetailScreen(taskId: t.id),
                    closedBuilder: (_, VoidCallback open) => TaskRow(
                      task: t,
                      category: categories[t.categoryId],
                      clock: clock,
                      now: now,
                      subtaskProgress: progress[t.id],
                      rescheduleAtEnd: true,
                      onToggleDone: () => toggleTaskDone(context, ref, t),
                      onOpen: open,
                      onReschedule: () => openTaskForm(context, task: t),
                    ),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

/// Menu "Tampilkan tugas": centang status lalu Terapkan.
class _StatusFilterDialog extends StatefulWidget {
  const _StatusFilterDialog({required this.initial, required this.counts});

  static const Map<int, String> labels = <int, String>{
    TaskStatus.todo: AppTexts.kanbanTodo,
    TaskStatus.doing: AppTexts.kanbanDoing,
    TaskStatus.done: AppTexts.kanbanDone,
  };

  final Set<int> initial;
  final Map<int, int> counts;

  @override
  State<_StatusFilterDialog> createState() => _StatusFilterDialogState();
}

class _StatusFilterDialogState extends State<_StatusFilterDialog> {
  late final Set<int> _picked = <int>{...widget.initial};

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final bool all = _picked.length == _StatusFilterDialog.labels.length;

    Widget option(
      String label,
      bool? value,
      VoidCallback onTap, [
      int? count,
    ]) => CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      tristate: value == null,
      activeColor: context.rbColors.primary,
      checkboxShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      value: value,
      title: Text(
        label,
        style: text.small.copyWith(color: context.rbColors.text),
      ),
      secondary: count == null ? null : Text('$count', style: text.caption),
      onChanged: (_) => setState(onTap),
    );

    return Dialog(
      backgroundColor: context.rbColors.card,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.bubble),
      alignment: Alignment.topRight,
      insetPadding: EdgeInsets.fromLTRB(
        space.screenPadding,
        RbSize.navBarHeight * 2,
        space.screenPadding,
        space.screenPadding,
      ),
      child: SizedBox(
        width: RbSize.filterMenuWidth,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(AppTexts.listFilterTitle, style: text.caption),
              option(
                AppTexts.homeCategoryAll,
                all ? true : (_picked.isEmpty ? false : null),
                () => all
                    ? _picked.clear()
                    : _picked.addAll(_StatusFilterDialog.labels.keys),
              ),
              for (final MapEntry<int, String> e
                  in _StatusFilterDialog.labels.entries)
                option(
                  e.value,
                  _picked.contains(e.key),
                  () => _picked.contains(e.key)
                      ? _picked.remove(e.key)
                      : _picked.add(e.key),
                  widget.counts[e.key],
                ),
              SizedBox(height: space.sm),
              TapShrink(
                child: FilledButton(
                  key: const Key('list_filter_apply'),
                  onPressed: _picked.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(_picked),
                  child: const Text(AppTexts.listFilterApply),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
