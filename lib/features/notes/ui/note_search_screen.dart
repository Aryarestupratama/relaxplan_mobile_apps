import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_groups.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/search/ui/search_result_list.dart'
    show HighlightedText;
import 'package:relaxplan/features/search/ui/search_widgets.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Pencarian dari tab Catatan (mockup Pencarian Catatan): topik atau judul
/// tugas terhubung. Lokal saja; pencarian terakhir dipakai bersama layar
/// Pencarian lain.
class NoteSearchScreen extends ConsumerStatefulWidget {
  const NoteSearchScreen({super.key});

  @override
  ConsumerState<NoteSearchScreen> createState() => _NoteSearchScreenState();
}

class _NoteSearchScreenState extends ConsumerState<NoteSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _use(String query) {
    _controller.text = query;
    setState(() => _query = query);
  }

  void _remember() => ref.read(recentSearchesProvider.notifier).add(_query);

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Scaffold(
      backgroundColor: context.rbColors.card,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(
                space.sm,
                space.sm,
                space.screenPadding,
                space.sm,
              ),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: AppTexts.back,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(RbIcons.back, color: context.rbColors.primary),
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Semantics(
                      label: AppTexts.searchFieldLabel,
                      child: TextField(
                        key: const Key('search_field'),
                        controller: _controller,
                        autofocus: true,
                        autocorrect: false,
                        textInputAction: TextInputAction.search,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(
                            AppConstants.searchQueryMaxChars,
                          ),
                        ],
                        onChanged: (String v) => setState(() => _query = v),
                        onSubmitted: (_) => _remember(),
                        decoration: InputDecoration(
                          hintText: AppTexts.noteSearchHint,
                          prefixIcon: const Icon(
                            RbIcons.search,
                            size: RbSize.iconSmall,
                          ),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  key: const Key('search_clear'),
                                  tooltip: AppTexts.searchClear,
                                  onPressed: () => _use(''),
                                  icon: const Icon(
                                    RbIcons.close,
                                    size: RbSize.iconSmall,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TaskSearch.terms(_query).isEmpty ? _recent() : _results(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recent() {
    final space = context.rbSpace;
    final List<String> recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView(
      padding: EdgeInsets.all(space.screenPadding),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                AppTexts.searchRecent,
                style: context.rbText.h3.copyWith(fontSize: 16),
              ),
            ),
            TextButton(
              onPressed: ref.read(recentSearchesProvider.notifier).clear,
              child: const Text(AppTexts.delete),
            ),
          ],
        ),
        Wrap(
          spacing: space.sm,
          children: <Widget>[
            for (final String q in recent)
              SearchPill(label: q, icon: RbIcons.clock, onTap: () => _use(q)),
          ],
        ),
      ],
    );
  }

  Widget _results() {
    final space = context.rbSpace;
    final AsyncValue<List<Note>> notes = ref.watch(notesProvider);
    if (notes.hasError) {
      return const Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: RbIcons.navNotes,
            title: AppTexts.noteErrorTitle,
            message: AppTexts.noteErrorBody,
          ),
        ),
      );
    }
    if (!notes.hasValue) {
      return const SizedBox.shrink();
    }
    final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final List<Note> found = <Note>[
      for (final NoteGroup group in groupNotes(
        notes.requireValue,
        taskTitles: <String, String>{for (final Task t in tasks) t.id: t.title},
        query: _query,
      ))
        ...group.notes,
    ];
    if (found.isEmpty) {
      return _empty();
    }
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.all(space.screenPadding),
      itemCount: found.length + 1,
      separatorBuilder: (BuildContext context, int i) => i == 0
          ? const SizedBox.shrink()
          : Divider(
              height: RbSize.borderWidth,
              thickness: RbSize.borderWidth,
              color: context.rbColors.hairline,
            ),
      itemBuilder: (BuildContext context, int i) => i == 0
          ? Semantics(
              header: true,
              child: Text(
                '${AppTexts.notesTitle} (${found.length})',
                style: context.rbText.h3.copyWith(fontSize: 16),
              ),
            )
          : _row(found[i - 1]),
    );
  }

  Widget _row(Note note) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? category = ref.watch(categoryMapProvider)[note.categoryId];
    final TextStyle meta = text.small.copyWith(color: colors.textSecondary);
    return InkWell(
      key: ValueKey<String>('note_search_result_${note.id}'),
      onTap: () {
        _remember();
        context.push(AppRoutes.notePath(note.id));
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HighlightedText(note.topic, TaskSearch.terms(_query), text.body),
            SizedBox(height: space.xs),
            Wrap(
              spacing: space.md,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                if (category != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: RbSize.categoryDot,
                        height: RbSize.categoryDot,
                        decoration: BoxDecoration(
                          color: colors.categoryDot(category.colorKey),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: space.xs),
                      Flexible(child: Text(category.name, style: meta)),
                    ],
                  ),
                Text(TaskLabels.dayMonth(note.noteDate), style: meta),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: SingleChildScrollView(
        child: Semantics(
          liveRegion: true,
          container: true,
          explicitChildNodes: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              EmptyState(
                icon: RbIcons.search,
                iconBackground: context.rbColors.tint,
                title: AppTexts.noteLinkNoMatchTitle,
                message: AppTexts.noteLinkNoMatchBody,
              ),
              TextButton(
                key: const Key('note_search_create'),
                onPressed: () => context.push(AppRoutes.noteNew),
                child: const Text(AppTexts.noteSearchCreate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
