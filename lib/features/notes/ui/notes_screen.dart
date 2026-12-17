import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/home/ui/home_category_chips.dart';
import 'package:relaxplan/features/notes/state/note_groups.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_card.dart';
import 'package:relaxplan/features/notes/ui/study_tracker_view.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Catatan: daftar (FR-P030, mockup 32). Membaca data lokal saja, jadi bekerja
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

  /// Catatan yang tombol aksinya terbuka; paling banyak satu.
  String? _openId;

  Widget _headerButton(String tooltip, IconData icon, String route) {
    return IconButton(
      tooltip: tooltip,
      constraints: const BoxConstraints(
        minWidth: RbSize.touchTarget,
        minHeight: RbSize.touchTarget,
      ),
      onPressed: () async {
        await context.push(route);
      },
      icon: Icon(icon, color: context.rbColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        AppTexts.notesTitle,
                        style: context.rbText.h1,
                      ),
                    ),
                  ),
                ),
                if (!_tracker)
                  _headerButton(
                    AppTexts.noteAdd,
                    RbIcons.add,
                    AppRoutes.noteNew,
                  ),
                _headerButton(
                  AppTexts.noteSearchOpen,
                  RbIcons.search,
                  AppRoutes.search,
                ),
              ],
            ),
            SizedBox(height: space.md),
            AppSegmentedControl<bool>(
              segments: const <AppSegment<bool>>[
                AppSegment<bool>(value: false, label: AppTexts.notesTitle),
                AppSegment<bool>(value: true, label: AppTexts.noteTracker),
              ],
              selected: _tracker,
              onChanged: (value) => setState(() {
                _tracker = value;
                _openId = null;
              }),
            ),
            SizedBox(height: space.md),
            if (_tracker) const StudyTrackerView() else ..._notes(context),
          ],
        ),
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
      HomeCategoryChips(
        categories: categories,
        selectedId: _categoryId,
        onSelected: (String? id) => setState(() {
          _categoryId = id;
          _openId = null;
        }),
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
        Semantics(
          header: true,
          child: Text(
            title(group.date),
            style: text.small.copyWith(color: colors.textSecondary),
          ),
        ),
        for (final Note note in group.notes) ...<Widget>[
          SizedBox(height: space.sm),
          NoteCard(
            key: ValueKey<String>(note.id),
            note: note,
            open: _openId == note.id,
            onOpenChanged: (bool value) => setState(() {
              if (value) {
                _openId = note.id;
              } else if (_openId == note.id) {
                _openId = null;
              }
            }),
          ),
        ],
      ],
    ];
  }
}
