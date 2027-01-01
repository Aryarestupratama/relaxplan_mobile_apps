import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/categories/ui/category_form_sheet.dart';
import 'package:relaxplan/features/categories/ui/category_icon_box.dart';
import 'package:relaxplan/features/home/state/category_task_counts.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Kategori saya (mockup 40, FR-P034): daftar kategori yang dapat diurutkan,
/// diubah, dan (khusus kustom) dihapus. Jumlah tugas hanya yang belum
/// selesai, sama dengan Beranda.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  /// Urutan hasil seret yang belum tampil di aliran data, agar kartu tidak
  /// melompat balik sesaat.
  List<String>? _pendingOrder;

  List<Category> _ordered(List<Category> all) {
    final List<String>? order = _pendingOrder;
    if (order == null) {
      return all;
    }
    final Map<String, Category> byId = <String, Category>{
      for (final Category c in all) c.id: c,
    };
    return <Category>[
      for (final String id in order) ?byId[id],
      for (final Category c in all)
        if (!order.contains(c.id)) c,
    ];
  }

  Future<void> _reorder(List<Category> items, int from, int to) async {
    final List<String> ids = <String>[for (final Category c in items) c.id];
    ids.insert(to, ids.removeAt(from));
    setState(() => _pendingOrder = ids);
    try {
      await ref.read(categoryRepositoryProvider).reorder(ids);
    } on Object {
      if (mounted) {
        setState(() => _pendingOrder = null);
        Snack.show(context, AppTexts.categorySaveFailed);
      }
    }
  }

  Future<void> _delete(Category category) async {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      title: AppTexts.categoryDeleteTitle,
      message: AppTexts.categoryDeleteMessage(category.name),
      confirmLabel: AppTexts.categoryDeleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    try {
      await ref.read(categoryRepositoryProvider).delete(category.id);
    } on Object {
      if (mounted) {
        Snack.show(context, AppTexts.categorySaveFailed);
      }
    }
  }

  void _create() => unawaited(CategoryFormSheet.show(context));

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;

    ref.listen(categoriesProvider, (_, next) {
      final List<Category>? all = next.value;
      final List<String>? order = _pendingOrder;
      if (all != null &&
          order != null &&
          listEquals(<String>[for (final Category c in all) c.id], order)) {
        setState(() => _pendingOrder = null);
      }
    });

    final AsyncValue<List<Category>> categories = ref.watch(categoriesProvider);
    final List<Category> items = _ordered(categories.value ?? <Category>[]);
    final Map<String, int> counts = CategoryTaskCounts.of(
      ref.watch(tasksProvider).value ?? <Task>[],
    );

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(backgroundColor: colors.surfaceAlt),
      body: SafeArea(
        child: categories.isLoading && !categories.hasValue
            ? const Center(child: CircularProgressIndicator())
            : ReorderableListView.builder(
                padding: EdgeInsets.all(space.screenPadding),
                buildDefaultDragHandles: false,
                header: Padding(
                  padding: EdgeInsets.only(bottom: space.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(AppTexts.categoriesTitle, style: text.h1),
                      ),
                      SizedBox(height: space.xs),
                      Text(
                        AppTexts.categoriesSubtitle,
                        style: text.small.copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                footer: Padding(
                  padding: EdgeInsets.only(top: space.md),
                  child: Material(
                    color: colors.card,
                    borderRadius: RbRadius.group,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const Key('category_add_card'),
                      onTap: _create,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: RbSize.settingsRowHeight,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(space.md),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: RbSize.settingsIconBox,
                                height: RbSize.settingsIconBox,
                                decoration: BoxDecoration(
                                  color: colors.soft,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  RbIcons.add,
                                  size: RbSize.iconSmall,
                                  color: colors.primary,
                                ),
                              ),
                              SizedBox(width: space.md),
                              Expanded(
                                child: Text(
                                  AppTexts.categoriesAdd,
                                  style: text.body.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                itemCount: items.length,
                onReorderItem: (from, to) =>
                    unawaited(_reorder(items, from, to)),
                itemBuilder: (context, index) {
                  final Category category = items[index];
                  return _CategoryCard(
                    key: ValueKey<String>(category.id),
                    index: index,
                    isLast: index == items.length - 1,
                    category: category,
                    taskCount: counts[category.id] ?? 0,
                    onEdit: () => unawaited(
                      CategoryFormSheet.show(
                        context,
                        category: category,
                        taskCount: counts[category.id] ?? 0,
                      ),
                    ),
                    onDelete: () => unawaited(_delete(category)),
                  );
                },
              ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.index,
    required this.isLast,
    required this.category,
    required this.taskCount,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final int index;
  final bool isLast;
  final Category category;
  final int taskCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final Radius corner = RbRadius.group.topLeft;

    // Tekan lama pada baris untuk mengurutkan (tanpa pegangan, mockup 40).
    return ReorderableDelayedDragStartListener(
      index: index,
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.vertical(
          top: index == 0 ? corner : Radius.zero,
          bottom: isLast ? corner : Radius.zero,
        ),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: space.md),
          padding: EdgeInsets.symmetric(vertical: space.md),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isLast ? Colors.transparent : colors.hairline,
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              CategoryIconBox(
                colorKey: category.colorKey,
                iconKey: category.iconKey,
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      category.name,
                      style: text.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      AppTexts.categoriesTaskCount(taskCount),
                      style: text.small.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              PopupMenuButton<VoidCallback>(
                popUpAnimationStyle: appMenuMotion(context),
                shape: const RoundedRectangleBorder(
                  borderRadius: RbRadius.card,
                ),
                key: Key('category_menu_${category.id}'),
                tooltip: AppTexts.categoryOptions(category.name),
                icon: Icon(RbIcons.more, color: colors.primary),
                onSelected: (action) => action(),
                itemBuilder: (_) => <PopupMenuEntry<VoidCallback>>[
                  PopupMenuItem<VoidCallback>(
                    value: onEdit,
                    child: const Text(AppTexts.categoryEditAction),
                  ),
                  if (!category.isDefault)
                    PopupMenuItem<VoidCallback>(
                      value: onDelete,
                      child: Text(
                        AppTexts.categoryDeleteAction,
                        style: text.body.copyWith(color: colors.danger),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
