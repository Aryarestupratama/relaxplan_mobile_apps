import 'package:relaxplan/shared/widgets/tap_shrink.dart';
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
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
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
import 'package:relaxplan/shared/widgets/soft_panel.dart';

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

  /// Catatan yang cocok; null selama kata kunci kosong atau data belum ada.
  List<Note>? _matches() {
    if (TaskSearch.terms(_query).isEmpty) {
      return null;
    }
    final AsyncValue<List<Note>> notes = ref.watch(notesProvider);
    if (notes.hasError || !notes.hasValue) {
      return null;
    }
    final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    return <Note>[
      for (final NoteGroup group in groupNotes(
        notes.requireValue,
        taskTitles: <String, String>{for (final Task t in tasks) t.id: t.title},
        query: _query,
      ))
        ...group.notes,
    ];
  }

  OutlineInputBorder _fieldBorder(double width) => OutlineInputBorder(
    borderRadius: RbRadius.pill,
    borderSide: BorderSide(color: context.rbColors.inputBorder, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final colors = context.rbColors;
    final List<Note>? found = _matches();
    // Latar abu hanya saat ada hasil (mockup Pencarian Catatan).
    final bool hasResults = found != null && found.isNotEmpty;
    return Scaffold(
      backgroundColor: hasResults ? colors.surfaceAlt : colors.card,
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
                          filled: true,
                          fillColor: hasResults
                              ? colors.card
                              : colors.surfaceAlt,
                          enabledBorder: _fieldBorder(RbSize.borderWidth),
                          focusedBorder: _fieldBorder(
                            RbSize.borderWidthSelected,
                          ),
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
              child: TaskSearch.terms(_query).isEmpty
                  ? _recent()
                  : _results(found),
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
            Expanded(child: Text(AppTexts.searchRecent, style: _section())),
            TextButton(
              onPressed: ref.read(recentSearchesProvider.notifier).clear,
              child: Text(
                AppTexts.delete,
                style: context.rbText.caption.copyWith(
                  color: context.rbColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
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

  TextStyle _section() => context.rbText.small.copyWith(
    color: context.rbColors.text,
    fontWeight: FontWeight.w700,
  );

  Widget _results(List<Note>? found) {
    final space = context.rbSpace;
    if (ref.watch(notesProvider).hasError) {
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
    if (found == null) {
      return const SizedBox.shrink();
    }
    if (found.isEmpty) {
      return _empty();
    }
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.all(space.screenPadding),
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            '${AppTexts.notesTitle} (${found.length})',
            style: _section(),
          ),
        ),
        SizedBox(height: space.sm),
        SoftPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (int i, Note note) in found.indexed) ...<Widget>[
                if (i > 0)
                  Divider(
                    height: RbSize.borderWidth,
                    thickness: RbSize.borderWidth,
                    color: context.rbColors.hairline,
                  ),
                _row(note),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(Note note) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? category = ref.watch(categoryMapProvider)[note.categoryId];
    final TextStyle meta = text.caption.copyWith(color: colors.textSecondary);
    return InkWell(
      key: ValueKey<String>('note_search_result_${note.id}'),
      onTap: () {
        _remember();
        context.push(AppRoutes.notePath(note.id));
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            HighlightedText(
              note.topic,
              TaskSearch.terms(_query),
              text.small.copyWith(
                color: colors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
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
    final colors = context.rbColors;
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
                title: AppTexts.noteLinkNoMatchTitle,
                message: AppTexts.noteLinkNoMatchBody,
                titleStyle: context.rbText.body.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: RbRadius.pill,
                  boxShadow: RbShadow.panel(colors),
                ),
                child: TapShrink(
                  child: FilledButton(
                    key: const Key('note_search_create'),
                    onPressed: () => context.push(AppRoutes.noteNew),
                    child: const Text(AppTexts.noteSearchCreate),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
