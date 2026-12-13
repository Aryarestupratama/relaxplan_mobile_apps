import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/search/ui/search_result_list.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';

/// Pencarian tugas (SCR-P34, FR-P027): isian di atas, hasil di bawahnya
/// langsung saat mengetik. Sepenuhnya lokal, jadi bekerja tanpa internet.
/// Pencarian catatan dan lampiran menyusul di Fase 3.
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

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppTexts.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(RbIcons.back, color: context.rbColors.primary),
        ),
        title: Semantics(header: true, child: const Text(AppTexts.searchTitle)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.sm,
              space.screenPadding,
              space.sm,
            ),
            child: InputField(
              key: const Key('search_field'),
              label: AppTexts.searchFieldLabel,
              hint: AppTexts.searchFieldHint,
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
              suffix: _query.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('search_clear'),
                      tooltip: AppTexts.searchClear,
                      constraints: const BoxConstraints(
                        minWidth: RbSize.touchTarget,
                        minHeight: RbSize.touchTarget,
                      ),
                      onPressed: _clear,
                      icon: const Icon(RbIcons.close, size: RbSize.iconSmall),
                    ),
            ),
          ),
          Expanded(child: _results()),
        ],
      ),
    );
  }

  Widget _results() {
    if (TaskSearch.terms(_query).isEmpty) {
      return const _Message(
        title: AppTexts.searchStartTitle,
        message: AppTexts.searchStartMessage,
      );
    }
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
          data: (TaskListModel model) => model.isEmpty
              ? _Message(
                  title: AppTexts.searchEmptyTitle,
                  message: AppTexts.searchEmptyMessage,
                  actionLabel: AppTexts.searchClear,
                  onAction: _clear,
                )
              : SearchResultList(model: model),
        );
  }
}

/// Ajakan mengetik atau hasil kosong. Dapat digulir karena papan ketik
/// menyisakan ruang yang sempit.
class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Semantics(
          liveRegion: true,
          container: true,
          explicitChildNodes: true,
          child: EmptyState(
            icon: RbIcons.search,
            title: title,
            message: message,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
      ),
    );
  }
}
