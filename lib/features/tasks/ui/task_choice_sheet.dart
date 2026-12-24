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
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';

/// Hasil sheet Prioritas. [assess] benar bila pengguna memilih menilai lewat
/// Penting dan Mendesak.
typedef TaskPriorityResult = ({int priority, bool assess});

/// Sheet Prioritas pada formulir tugas. Null bila ditutup tanpa \"Selesai\"
/// atau panah kembali.
Future<TaskPriorityResult?> showTaskPrioritySheet(
  BuildContext context, {
  required int selected,
}) {
  return showTaskSubSheet<TaskPriorityResult>(
    context,
    builder: (_) => _PrioritySheet(initial: selected),
  );
}

/// Sheet Kategori pada formulir tugas. `id` null berarti tanpa kategori
/// (ketuk lagi kategori terpilih); hasil null berarti dibatalkan.
Future<({String? id})?> showTaskCategorySheet(
  BuildContext context, {
  required String? selected,
}) {
  return showTaskSubSheet<({String? id})>(
    context,
    builder: (_) => _CategorySheet(initial: selected),
  );
}

class _PrioritySheet extends StatefulWidget {
  const _PrioritySheet({required this.initial});

  final int initial;

  @override
  State<_PrioritySheet> createState() => _PrioritySheetState();
}

class _PrioritySheetState extends State<_PrioritySheet> {
  late int _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return TaskSubSheetScaffold(
      title: AppTexts.pickPriorityTitle,
      footerDivider: true,
      onDone: () =>
          Navigator.of(context).pop((priority: _selected, assess: false)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int p, Color color) in <(int, Color)>[
            (TaskPriority.high, colors.priorityHigh),
            (TaskPriority.medium, colors.priorityMedium),
            (TaskPriority.low, colors.priorityLow),
          ])
            _ChoiceRow(
              key: Key('task_priority_option_$p'),
              label: TaskLabels.priority(p),
              selected: p == _selected,
              leading: Icon(
                RbIcons.flagFilled,
                size: RbSize.iconSmall,
                color: color,
              ),
              onTap: () => setState(() => _selected = p),
            ),
          SizedBox(height: space.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('task_priority_assess'),
              onPressed: () =>
                  Navigator.of(context)
                      .pop((priority: _selected, assess: true)),
              child: const Text(AppTexts.priorityUseMatrix),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorySheet extends ConsumerStatefulWidget {
  const _CategorySheet({required this.initial});

  final String? initial;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet> {
  late String? _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final List<Category> categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];

    return TaskSubSheetScaffold(
      title: AppTexts.pickCategoryTitle,
      footerDivider: true,
      onDone: () => Navigator.of(context).pop((id: _selected)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final Category c in categories)
            _ChoiceRow(
              key: Key('task_category_option_${c.id}'),
              label: c.name,
              selected: c.id == _selected,
              leading: CategoryIconBox(
                colorKey: c.colorKey,
                iconKey: c.iconKey,
              ),
              // Kategori opsional (OQ-P49): ketuk lagi untuk melepas.
              onTap: () =>
                  setState(() => _selected = c.id == _selected ? null : c.id),
            ),
          InkWell(
            key: const Key('task_category_new'),
            borderRadius: RbRadius.input,
            onTap: () => CategoryFormSheet.show(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: space.sm),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: RbSize.settingsIconBox,
                      child: Icon(
                        RbIcons.add,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                    ),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Text(
                        AppTexts.categoryNewTitle,
                        style: context.rbText.body,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris pilihan: latar lembut dan centang bila terpilih, garis pemisah di
/// bawahnya bila tidak.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.leading,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? Colors.transparent : colors.border,
            ),
          ),
        ),
        child: Material(
          // Sedikit tembus agar kotak ikon lavender tetap terlihat.
          color: selected
              ? colors.soft.withValues(alpha: 0.7)
              : Colors.transparent,
          borderRadius: RbRadius.input,
          child: InkWell(
            borderRadius: RbRadius.input,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: space.sm,
                  vertical: space.xs,
                ),
                child: Row(
                  children: <Widget>[
                    leading,
                    SizedBox(width: space.md),
                    Expanded(child: Text(label, style: context.rbText.body)),
                    if (selected)
                      Icon(
                        RbIcons.check,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
