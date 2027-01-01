import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/search/ui/search_result_list.dart';
import 'package:relaxplan/features/search/ui/search_widgets.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Pencarian dari Beranda (SCR-P34, FR-P027): isian di atas, hasil di bawahnya
/// langsung saat mengetik. Sepenuhnya lokal, jadi bekerja tanpa internet.
/// Mencakup tugas, catatan, dan lampiran.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) => setState(() => _query = value);

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  SearchFilter _filter = SearchFilter.all;

  void _use(String query, [SearchFilter filter = SearchFilter.all]) {
    _controller.text = query;
    setState(() {
      _query = query;
      _filter = filter;
    });
  }

  OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: RbRadius.pill,
    borderSide: BorderSide(color: color, width: RbSize.borderWidth),
  );

  void _remember() => ref.read(recentSearchesProvider.notifier).add(_query);

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final bool searching = TaskSearch.terms(_query).isNotEmpty;

    return Scaffold(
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
                        onChanged: _onChanged,
                        onSubmitted: (_) => _remember(),
                        decoration: InputDecoration(
                          hintText: AppTexts.searchFieldHint,
                          filled: true,
                          fillColor: context.rbColors.surfaceAlt,
                          border: _fieldBorder(Colors.transparent),
                          enabledBorder: _fieldBorder(Colors.transparent),
                          focusedBorder: _fieldBorder(context.rbColors.border),
                          prefixIcon: const Icon(
                            RbIcons.search,
                            size: RbSize.iconSmall,
                          ),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  key: const Key('search_clear'),
                                  tooltip: AppTexts.searchClear,
                                  onPressed: _clear,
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
            // Saringan selalu tampil, juga sebelum mengetik (mockup Pencarian).
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
              child: Row(
                children: <Widget>[
                  for (final SearchFilter f in SearchFilter.values)
                    Padding(
                      padding: EdgeInsets.only(right: space.sm),
                      child: SearchPill(
                        label: f.label,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: searching ? _results() : _start()),
          ],
        ),
      ),
    );
  }

  Widget _start() {
    final space = context.rbSpace;
    final text = context.rbText;
    final List<String> recent = ref.watch(recentSearchesProvider);

    Widget shortcut(IconData icon, String label, VoidCallback onTap) => InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(space.md),
        child: Row(
          children: <Widget>[
            SearchIconBox(icon),
            SizedBox(width: space.md),
            Expanded(
              child: Text(
                label,
                style: text.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const Icon(RbIcons.chevronRight, size: RbSize.iconSmall),
          ],
        ),
      ),
    );

    return ListView(
      padding: EdgeInsets.all(space.screenPadding),
      children: <Widget>[
        if (recent.isNotEmpty) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(AppTexts.searchRecent, style: text.h3)),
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
          SizedBox(height: space.md),
        ],
        Semantics(
          header: true,
          child: Text(AppTexts.searchTry, style: text.h3),
        ),
        SizedBox(height: space.sm),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: <Widget>[
                shortcut(
                  RbIcons.calendar,
                  AppTexts.searchTryToday,
                  () =>
                      context.go(AppRoutes.tasksPath(view: AppRoutes.viewList)),
                ),
                Divider(height: 1, color: context.rbColors.border),
                shortcut(
                  RbIcons.navNotes,
                  AppTexts.searchTryNotes,
                  () => context.go(AppRoutes.notes),
                ),
                Divider(height: 1, color: context.rbColors.border),
                shortcut(
                  RbIcons.terms,
                  AppTexts.searchTryPdf,
                  () => _use('pdf', SearchFilter.attachments),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _results() {
    return ref
        .watch(searchResultsProvider(_query))
        .when(
          // Data lokal tampil seketika; tidak ada spinner (Design bagian 4).
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stackTrace) => SingleChildScrollView(
            padding: EdgeInsets.all(context.rbSpace.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.errorGeneric,
              onRetry: () => ref.invalidate(tasksProvider),
            ),
          ),
          data: (TaskListModel model) => SearchResultList(
            model: model,
            query: _query,
            filter: _filter,
            onOpen: _remember,
            empty: _empty(),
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
                animateIcon: true,
                title: AppTexts.searchAllEmptyTitle,
                message: AppTexts.searchAllEmptyMessage,
                actionLabel: AppTexts.searchAddTask,
                onAction: () => openTaskForm(
                  context,
                  prefill: TaskDraft(title: _query.trim()),
                ),
              ),
              TextButton(
                onPressed: _clear,
                child: const Text(AppTexts.searchClear),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
