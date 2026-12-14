import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/home/ui/home_header_button.dart';
import 'package:relaxplan/features/notes/state/note_groups.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_card.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Catatan: daftar (FR-P030, mockup 21). Membaca data lokal saja, jadi bekerja
/// tanpa internet.
class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  bool _tracker = false;
  String _query = '';
  String? _categoryId;

  Widget _headerButton(String tooltip, IconData icon, String route) {
    return HomeHeaderButton(
      tooltip: tooltip,
      onTap: () async {
        await context.push(route);
      },
      child: Icon(icon, color: context.rbColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: const Text(AppTexts.notesTitle)),
        actions: <Widget>[
          _headerButton(AppTexts.noteAdd, RbIcons.add, AppRoutes.noteNew),
          _headerButton(
            AppTexts.noteSearchOpen,
            RbIcons.search,
            AppRoutes.search,
          ),
          _headerButton(
            AppTexts.noteNotificationsOpen,
            RbIcons.bell,
            AppRoutes.notifications,
          ),
          SizedBox(width: space.sm),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(space.screenPadding),
        children: <Widget>[
          AppSegmentedControl<bool>(
            segments: const <AppSegment<bool>>[
              AppSegment<bool>(value: false, label: AppTexts.notesTitle),
              AppSegment<bool>(value: true, label: AppTexts.noteTracker),
            ],
            selected: _tracker,
            onChanged: (value) => setState(() => _tracker = value),
          ),
          SizedBox(height: space.md),
          if (_tracker)
            const EmptyState(
              icon: RbIcons.navNotes,
              title: AppTexts.notesSoonTitle,
              message: AppTexts.noteTrackerSoon,
            )
          else
            ..._notes(context),
        ],
      ),
    );
  }

  List<Widget> _notes(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final notes = ref.watch(notesProvider);
    final categories = ref.watch(categoryMapProvider).values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final String today = ref.watch(noteTodayProvider);
    final List<NoteGroup> groups = groupNotes(
      notes.value ?? const <Note>[],
      taskTitles: <String, String>{for (final Task t in tasks) t.id: t.title},
      query: _query,
      categoryId: _categoryId,
    );

    String title(String? date) {
      if (date == null) {
        return AppTexts.notePinned;
      }
      final String day = TaskLabels.formDate(date, now: DateTime.parse(today));
      return date == today ? AppTexts.noteToday(day) : day;
    }

    return <Widget>[
      TextField(
        key: const Key('note_search_field'),
        onChanged: (value) => setState(() => _query = value),
        decoration: const InputDecoration(
          hintText: AppTexts.noteSearchHint,
          prefixIcon: Icon(RbIcons.search),
        ),
      ),
      SizedBox(height: space.sm),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: space.sm,
          children: <Widget>[
            AppChip(
              label: AppTexts.noteAll,
              selected: _categoryId == null,
              onTap: () => setState(() => _categoryId = null),
            ),
            for (final Category c in categories)
              AppChip(
                label: c.name,
                selected: _categoryId == c.id,
                onTap: () => setState(() => _categoryId = c.id),
              ),
          ],
        ),
      ),
      if (notes.hasError)
        const EmptyState(
          icon: RbIcons.navNotes,
          title: AppTexts.noteErrorTitle,
          message: AppTexts.noteErrorBody,
        )
      else if (!notes.hasValue)
        const Center(child: CircularProgressIndicator())
      else if (groups.isEmpty)
        const EmptyState(
          icon: RbIcons.navNotes,
          title: AppTexts.noteEmptyTitle,
          message: AppTexts.noteEmptyBody,
        ),
      for (final NoteGroup group in groups) ...<Widget>[
        SizedBox(height: space.sectionGap),
        Row(
          spacing: space.sm,
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title(group.date), style: text.h3),
              ),
            ),
            Text(
              AppTexts.noteCount(group.notes.length),
              style: text.small.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
        for (final Note note in group.notes) ...<Widget>[
          SizedBox(height: space.sm),
          NoteCard(key: ValueKey<String>(note.id), note: note),
        ],
      ],
    ];
  }
}
