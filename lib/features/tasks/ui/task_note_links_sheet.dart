import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_groups.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/grouped_card.dart';

/// Memilih catatan belajar untuk sebuah tugas (FR-P004a). [changes] berisi
/// hanya pilihan yang diubah pengguna: ID catatan ke terhubung atau tidak.
/// [taskId] null untuk tugas baru.
Future<Map<String, bool>?> showTaskNoteLinksSheet(
  BuildContext context, {
  required String? taskId,
  required Map<String, bool> changes,
}) {
  return showTaskSubSheet<Map<String, bool>>(
    context,
    builder: (_) => _TaskNoteLinksSheet(taskId: taskId, changes: changes),
  );
}

class _TaskNoteLinksSheet extends ConsumerStatefulWidget {
  const _TaskNoteLinksSheet({required this.taskId, required this.changes});

  final String? taskId;
  final Map<String, bool> changes;

  @override
  ConsumerState<_TaskNoteLinksSheet> createState() =>
      _TaskNoteLinksSheetState();
}

class _TaskNoteLinksSheetState extends ConsumerState<_TaskNoteLinksSheet> {
  late final Map<String, bool> _changes = Map<String, bool>.of(widget.changes);

  final TextEditingController _search = TextEditingController();
  String? _categoryId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _isLinked(Note note) => _changes[note.id] ?? _isSaved(note);

  void _unlink(List<Note> linked) {
    setState(() {
      for (final Note note in linked) {
        if (_isSaved(note)) {
          _changes[note.id] = false;
        } else {
          _changes.remove(note.id);
        }
      }
    });
  }

  /// Label kelompok relatif terhadap [today]; minggu dimulai Senin.
  String _groupLabel(String? date, String today) {
    if (date == null) {
      return AppTexts.notePinned;
    }
    final int? age = FloatingTime.daysBetween(date, today);
    final DateTime? now = FloatingTime.parseDate(today);
    if (age == null || now == null) {
      return date;
    }
    if (age < 0) {
      return AppTexts.noteGroupUpcoming;
    }
    if (age == 0) {
      return AppTexts.today;
    }
    if (age == 1) {
      return AppTexts.inboxYesterday;
    }
    final int sinceMonday = now.weekday - DateTime.monday;
    if (age <= sinceMonday) {
      return AppTexts.noteGroupThisWeek;
    }
    if (age <= sinceMonday + DateTime.daysPerWeek) {
      return AppTexts.noteGroupLastWeek;
    }
    return AppTexts.noteGroupOlder;
  }

  bool _isSaved(Note note) =>
      widget.taskId != null && note.taskId == widget.taskId;

  Future<void> _toggle(Note note, bool linked) async {
    // Satu catatan hanya milik satu tugas: memindahkan perlu persetujuan.
    if (linked && note.taskId != null && !_isSaved(note)) {
      final bool move = await AppConfirmDialog.show(
        context,
        title: AppTexts.noteMoveTitle,
        message: AppTexts.noteMoveBody,
        confirmLabel: AppTexts.noteMoveConfirm,
      );
      if (!move || !mounted) {
        return;
      }
    }
    setState(() {
      if (linked == _isSaved(note)) {
        _changes.remove(note.id);
      } else {
        _changes[note.id] = linked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final List<Note>? notes = ref.watch(notesProvider).value;
    final Map<String, Category> categoryMap = ref.watch(categoryMapProvider);
    final List<Category> categories = categoryMap.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final Map<String, String> taskTitles = <String, String>{
      for (final Task t in ref.watch(tasksProvider).value ?? const <Task>[])
        t.id: t.title,
    };
    final String today = ref.watch(noteTodayProvider);
    final List<Note> linked = <Note>[
      for (final Note n in notes ?? const <Note>[])
        if (_isLinked(n)) n,
    ];
    final List<NoteGroup> groups = groupNotes(
      notes ?? const <Note>[],
      taskTitles: taskTitles,
      query: _search.text,
      categoryId: _categoryId,
    );

    // Kelompok berurutan dengan label sama disatukan dalam satu kartu.
    final List<(String, List<Widget>)> sections = <(String, List<Widget>)>[];
    for (final NoteGroup group in groups) {
      final String label = _groupLabel(group.date, today);
      if (sections.isEmpty || sections.last.$1 != label) {
        sections.add((label, <Widget>[]));
      }
      for (final Note note in group.notes) {
        sections.last.$2.add(
          _NoteRow(
            key: Key('task_note_link_${note.id}'),
            note: note,
            category: categoryMap[note.categoryId],
            taskTitle: taskTitles[note.taskId],
            selected: _isLinked(note),
            onTap: () => _toggle(note, !_isLinked(note)),
          ),
        );
      }
    }
    final List<Widget> list = <Widget>[
      for (final (String label, List<Widget> rows) in sections) ...<Widget>[
        Padding(
          padding: EdgeInsets.only(top: space.md, bottom: space.xs),
          child: Semantics(
            header: true,
            child: Text(label, style: text.caption),
          ),
        ),
        GroupedCard(children: rows),
      ],
    ];
    OutlineInputBorder line(Color color) => OutlineInputBorder(
      borderRadius: RbRadius.card,
      borderSide: BorderSide(color: color),
    );

    return TaskSubSheetScaffold(
      title: AppTexts.noteLinkPickTitle,
      onDone: () => Navigator.of(context).pop(_changes),
      doneEnabled: linked.isNotEmpty || _changes.isNotEmpty,
      secondaryLabel: linked.isEmpty ? null : AppTexts.noteLinkClear,
      onSecondary: () => _unlink(linked),
      secondaryKey: const Key('task_note_links_clear'),
      footerDivider: true,
      backKey: const Key('task_note_links_back'),
      doneKey: const Key('task_note_links_done'),
      // Tinggi minimum agar sheet tidak melompat saat daftar disaring.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height / 2,
        ),
        child: notes == null
            ? const Center(child: CircularProgressIndicator())
            : notes.isEmpty
            ? Text(AppTexts.noteLinkEmpty, style: text.body)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextField(
                    key: const Key('task_note_links_search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    style: text.small.copyWith(color: colors.text),
                    decoration: InputDecoration(
                      hintText: AppTexts.noteLinkSearchHint,
                      hintStyle: text.small.copyWith(color: colors.textMuted),
                      filled: true,
                      fillColor: colors.surfaceAlt,
                      contentPadding: EdgeInsets.symmetric(vertical: space.md),
                      border: line(Colors.transparent),
                      enabledBorder: line(Colors.transparent),
                      focusedBorder: line(colors.primary),
                      prefixIcon: const Icon(
                        RbIcons.search,
                        size: RbSize.iconSmall,
                      ),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: AppTexts.searchClear,
                              onPressed: () => setState(_search.clear),
                              icon: const Icon(RbIcons.close),
                            ),
                    ),
                  ),
                  SizedBox(height: space.sm),
                  _CategoryFilter(
                    categories: categories,
                    selectedId: _categoryId,
                    onSelected: (String? id) =>
                        setState(() => _categoryId = id),
                  ),
                  if (list.isEmpty)
                    const EmptyState(
                      icon: RbIcons.search,
                      title: AppTexts.noteLinkNoMatchTitle,
                      message: AppTexts.noteLinkNoMatchBody,
                    )
                  else
                    ...list,
                ],
              ),
      ),
    );
  }
}

/// Satu catatan: topik, lalu kategori, tugas tertaut, dan tanggal.
class _NoteRow extends StatelessWidget {
  const _NoteRow({
    super.key,
    required this.note,
    required this.category,
    required this.taskTitle,
    required this.selected,
    required this.onTap,
  });

  final Note note;
  final Category? category;
  final String? taskTitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? c = category;
    final String? task = taskTitle;

    Widget meta(Widget leading, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        leading,
        SizedBox(width: space.xs),
        Flexible(child: Text(label, style: text.caption)),
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.soft : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.md,
              vertical: space.sm,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        note.topic,
                        style: text.small.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: space.xs),
                      Wrap(
                        spacing: space.sm,
                        runSpacing: space.xs,
                        children: <Widget>[
                          if (c != null)
                            meta(
                              Container(
                                width: RbSize.categoryDot,
                                height: RbSize.categoryDot,
                                decoration: BoxDecoration(
                                  color: colors.categoryDot(c.colorKey),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              c.name,
                            ),
                          if (task != null)
                            meta(
                              Icon(
                                RbIcons.noteLink,
                                size: RbSize.iconTiny,
                                color: colors.primary,
                              ),
                              task,
                            ),
                          Text(
                            TaskLabels.dayMonth(note.noteDate),
                            style: text.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (selected) ...<Widget>[
                  SizedBox(width: space.sm),
                  Icon(
                    RbIcons.check,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip "Semua" dan kategori; panah muncul selama masih bisa digeser.
class _CategoryFilter extends StatefulWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  State<_CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<_CategoryFilter> {
  final ScrollController _scroll = ScrollController();
  bool _more = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _update(ScrollMetrics metrics) {
    final bool more = metrics.extentAfter > 0;
    if (more != _more) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _more = more);
        }
      });
    }
    return false;
  }

  void _next() {
    final ScrollPosition position = _scroll.position;
    final double target = (position.pixels + position.viewportDimension / 2)
        .clamp(0, position.maxScrollExtent);
    // Pengurangan gerak: langsung pindah (RULE-P055).
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: Durations.short4,
        curve: Curves.easeOut,
      );
    }
  }

  Widget _chip(String label, String? id) {
    final colors = context.rbColors;
    final bool selected = widget.selectedId == id;
    return Padding(
      padding: EdgeInsets.only(right: context.rbSpace.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: colors.primary,
        backgroundColor: colors.surfaceAlt,
        labelStyle: context.rbText.caption.copyWith(
          color: selected ? colors.onPrimary : colors.text,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
        side: BorderSide.none,
        onSelected: (_) => widget.onSelected(id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (n) => _update(n.metrics),
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: (n) => _update(n.metrics),
              child: SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    _chip(AppTexts.homeCategoryAll, null),
                    for (final Category c in widget.categories)
                      _chip(c.name, c.id),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_more)
          IconButton(
            tooltip: AppTexts.noteLinkMoreCategories,
            onPressed: _next,
            icon: const Icon(RbIcons.chevronRight),
          ),
      ],
    );
  }
}
