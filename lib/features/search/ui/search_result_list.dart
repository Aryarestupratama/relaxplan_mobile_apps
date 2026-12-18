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
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/features/tasks/ui/task_meta_chips.dart';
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
                (Note n) => TaskSearch.matches(terms, <String?>[
                  n.topic,
                  n.body,
                ]),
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

    Widget card(String route, List<Widget> children) => Padding(
      padding: EdgeInsets.only(bottom: space.cardGap),
      child: SurfaceCard(
        onTap: () {
          onOpen();
          context.push(route);
        },
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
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

    String noteMeta(Note n) => <String>[
      ?categories[n.categoryId]?.name,
      TaskLabels.dayShort(n.noteDate),
    ].join('  ');

    final List<Widget Function()> rows = <Widget Function()>[
      if (tasks.isNotEmpty)
        () => section(AppTexts.tasksTitle, tasks.length),
      for (final Task t in tasks)
        () => card(AppRoutes.taskDetailPath(t.id), <Widget>[
          Row(
            children: <Widget>[
              TaskCheckbox(
                checked: t.status == TaskStatus.done,
                label: t.status == TaskStatus.done
                    ? AppTexts.markNotDone(t.title)
                    : AppTexts.markDone(t.title),
                onChanged: () => unawaited(toggleTaskDone(context, ref, t)),
              ),
              SizedBox(width: space.sm),
              Expanded(child: _Highlighted(t.title, terms, text.h3)),
            ],
          ),
          TaskMetaChips(
            task: t,
            category: categories[t.categoryId],
            clock: clock,
            now: now,
          ),
        ]),
      if (notes.isNotEmpty)
        () => section(AppTexts.searchFilterNotes, notes.length),
      for (final Note n in notes)
        () => card(AppRoutes.notePath(n.id), <Widget>[
          _Highlighted(n.topic, terms, text.h3),
          Text(noteMeta(n), style: text.small),
          if ((n.body ?? '').isNotEmpty)
            _Highlighted(n.body!, terms, text.small, maxLines: 2),
        ]),
      if (files.isNotEmpty)
        () => section(AppTexts.searchFilterAttachments, files.length),
      for (final Attachment a in files)
        () => card(AppRoutes.attachmentPath(a.id), <Widget>[
          Row(
            children: <Widget>[
              Icon(RbIcons.attachment, color: context.rbColors.primary),
              SizedBox(width: space.sm),
              Expanded(child: _Highlighted(a.originalName, terms, text.h3)),
            ],
          ),
          Text(
            '${AttachmentLabels.size(a.sizeBytes)} \u00b7 ${owners[a.ownerId]}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.small,
          ),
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

/// Teks dengan kata yang dicari ditebalkan.
class _Highlighted extends StatelessWidget {
  const _Highlighted(this.value, this.terms, this.style, {this.maxLines = 2});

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
              color: context.rbColors.primary,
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
