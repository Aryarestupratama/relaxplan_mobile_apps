import 'dart:async';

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
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/search/ui/search_widgets.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/priority_pill.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Saringan hasil pencarian (mockup Pencarian).
enum SearchFilter {
  all(AppTexts.searchFilterAll),
  tasks(AppTexts.tasksTitle),
  notes(AppTexts.searchFilterNotes),
  attachments(AppTexts.searchFilterAttachments);

  const SearchFilter(this.label);
  final String label;
}

/// Hasil per kelompok: Tugas (belum selesai lalu selesai), Catatan, Lampiran.
/// [empty] tampil bila saringan tidak menghasilkan apa pun.
class SearchResultList extends ConsumerWidget {
  const SearchResultList({
    super.key,
    required this.model,
    required this.query,
    required this.filter,
    required this.onOpen,
    required this.empty,
  });

  final TaskListModel model;
  final String query;
  final SearchFilter filter;
  final VoidCallback onOpen;
  final Widget empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;
    final List<String> terms = TaskSearch.terms(query);
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final List<Note> allNotes = ref.watch(notesProvider).value ?? <Note>[];
    final List<Task> allTasks = ref.watch(tasksProvider).value ?? <Task>[];
    final Map<String, String> owners = <String, String>{
      for (final Task t in allTasks) t.id: t.title,
      for (final Note n in allNotes) n.id: n.topic,
    };

    final clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();

    bool shows(SearchFilter f) => filter == SearchFilter.all || filter == f;

    final List<Task> tasks = shows(SearchFilter.tasks)
        ? <Task>[...model.active, ...model.done]
        : <Task>[];
    final List<Note> notes = shows(SearchFilter.notes)
        ? allNotes
              .where(
                (Note n) =>
                    TaskSearch.matches(terms, <String?>[n.topic, n.body]),
              )
              .toList()
        : <Note>[];
    final List<Attachment> files = shows(SearchFilter.attachments)
        ? (ref.watch(searchAttachmentsProvider).value ?? <Attachment>[])
              .where(
                (Attachment a) =>
                    owners.containsKey(a.ownerId) &&
                    TaskSearch.matches(terms, <String?>[a.originalName]),
              )
              .toList()
        : <Attachment>[];

    if (tasks.isEmpty && notes.isEmpty && files.isEmpty) {
      return empty;
    }

    Widget row(String route, List<Widget> children) => InkWell(
      onTap: () {
        onOpen();
        context.push(route);
      },
      child: Padding(
        padding: EdgeInsets.all(space.md),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );

    // Satu kartu per bagian, antarbaris dipisah garis.
    Widget group(List<Widget> items) => Padding(
      padding: EdgeInsets.only(bottom: space.cardGap),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < items.length; i++) ...<Widget>[
                if (i > 0) Divider(height: 1, color: context.rbColors.border),
                items[i],
              ],
            ],
          ),
        ),
      ),
    );

    Widget section(String title, int count) => Padding(
      padding: EdgeInsets.only(top: space.sm, bottom: space.sm),
      child: Semantics(
        header: true,
        child: Text('$title ($count)', style: text.h3),
      ),
    );

    final List<Widget Function()> rows = <Widget Function()>[
      if (tasks.isNotEmpty) () => section(AppTexts.tasksTitle, tasks.length),
      if (tasks.isNotEmpty)
        () => group(<Widget>[
          for (final Task t in tasks)
            row(AppRoutes.taskDetailPath(t.id), <Widget>[
              _TaskRow(
                task: t,
                category: categories[t.categoryId],
                terms: terms,
                clock: clock,
                now: now,
                onToggleDone: () => unawaited(toggleTaskDone(context, ref, t)),
              ),
            ]),
        ]),
      if (notes.isNotEmpty)
        () => section(AppTexts.searchFilterNotes, notes.length),
      if (notes.isNotEmpty)
        () => group(<Widget>[
          for (final Note n in notes)
            row(AppRoutes.notePath(n.id), <Widget>[
              HighlightedText(
                n.topic,
                terms,
                text.body.copyWith(fontWeight: FontWeight.w700),
              ),
              if ((n.body ?? '').isNotEmpty)
                HighlightedText(n.body!, terms, text.small, maxLines: 1),
              SizedBox(height: space.xs),
              Wrap(
                spacing: space.md,
                runSpacing: space.xs,
                children: <Widget>[
                  if (categories[n.categoryId] case final Category cat)
                    _CategoryLabel(cat),
                  Text(TaskLabels.dayMonth(n.noteDate), style: text.small),
                ],
              ),
            ]),
        ]),
      if (files.isNotEmpty)
        () => section(AppTexts.searchFilterAttachments, files.length),
      if (files.isNotEmpty)
        () => group(<Widget>[
          for (final Attachment a in files)
            row(AppRoutes.attachmentPath(a.id), <Widget>[
              Row(
                children: <Widget>[
                  const SearchIconBox(RbIcons.attachment),
                  SizedBox(width: space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        HighlightedText(
                          a.originalName,
                          terms,
                          text.body.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          AttachmentLabels.size(a.sizeBytes),
                          style: text.small,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ]),
        ]),
    ];

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.xxxl,
      ),
      itemCount: rows.length,
      itemBuilder: (BuildContext context, int i) => rows[i](),
    );
  }
}

/// Kartu tugas hasil pencarian: centang, judul, prioritas berbendera, lalu
/// tanggal dan kategori. Prioritas selalu ditulis (RULE-P052).
class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.category,
    required this.terms,
    required this.clock,
    required this.now,
    required this.onToggleDone,
  });

  final Task task;
  final Category? category;
  final List<String> terms;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool isDone = task.status == TaskStatus.done;
    final String? overdue = TaskLabels.taskOverdue(
      task,
      clock: clock,
      now: now,
    );
    final String? dueDate = task.dueDate;
    final String? dueTime = task.dueTime;
    final String? dueText =
        overdue ??
        (dueDate == null
            ? null
            : FloatingTime.daysBetween(clock.displayDate(now), dueDate) == 0
            ? TaskLabels.due(
                dueDate: dueDate,
                dueTime: dueTime,
                clock: clock,
                now: now,
              )
            : <String>[
                TaskLabels.dayShort(dueDate),
                if (dueTime != null) TaskLabels.time(dueTime),
              ].join(', '));
    final TextStyle titleStyle = text.body.copyWith(
      fontWeight: FontWeight.w700,
    );
    final Widget title = HighlightedText(
      task.title,
      terms,
      isDone
          ? titleStyle.copyWith(
              decoration: TextDecoration.lineThrough,
              color: colors.textSecondary,
            )
          : titleStyle,
    );
    final Widget priority = PriorityPill(priority: task.priority);
    final bool stack = MediaQuery.textScalerOf(context).scale(16) >= 24;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TaskCheckbox(
          checked: isDone,
          label: isDone
              ? AppTexts.markNotDone(task.title)
              : AppTexts.markDone(task.title),
          onChanged: onToggleDone,
        ),
        SizedBox(width: space.xs),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (stack) ...<Widget>[
                  title,
                  SizedBox(height: space.xs),
                  priority,
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: title),
                      SizedBox(width: space.sm),
                      priority,
                    ],
                  ),
                SizedBox(height: space.xs),
                Wrap(
                  spacing: space.md,
                  runSpacing: space.xs,
                  children: <Widget>[
                    if (dueText != null)
                      Text(
                        dueText,
                        style: overdue == null
                            ? text.small
                            : text.small.copyWith(
                                color: colors.warning,
                                fontWeight: FontWeight.w700,
                              ),
                      ),
                    if (category case final Category cat) _CategoryLabel(cat),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Titik warna dan nama kategori.
class _CategoryLabel extends StatelessWidget {
  const _CategoryLabel(this.category);

  final Category category;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: RbSize.categoryDot,
          height: RbSize.categoryDot,
          decoration: BoxDecoration(
            color: context.rbColors.categoryDot(category.colorKey),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: context.rbSpace.xs),
        Flexible(child: Text(category.name, style: context.rbText.small)),
      ],
    );
  }
}

/// Teks dengan kata yang dicari ditebalkan.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.value,
    this.terms,
    this.style, {
    super.key,
    this.maxLines = 2,
  });

  final String value;
  final List<String> terms;
  final TextStyle style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final RegExp pattern = RegExp(
      terms.map(RegExp.escape).join('|'),
      caseSensitive: false,
    );
    final List<TextSpan> spans = <TextSpan>[];
    value.splitMapJoin(
      pattern,
      onMatch: (Match m) {
        spans.add(
          TextSpan(
            text: m[0],
            style: TextStyle(
              fontWeight: FontWeight.w800,
              backgroundColor: context.rbColors.soft,
            ),
          ),
        );
        return '';
      },
      onNonMatch: (String rest) {
        spans.add(TextSpan(text: rest));
        return '';
      },
    );
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}
