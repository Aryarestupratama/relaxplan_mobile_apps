import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Alternatif aksesibel untuk seret kartu antar kuadran (FR-P040b), pola yang
/// sama dengan "Pindahkan tugas" di Kanban. Null bila dibatalkan atau
/// kuadran tidak berubah.
Future<Quadrant?> showMoveQuadrantSheet(
  BuildContext context, {
  required Task task,
  required Quadrant current,
  Category? category,
}) {
  return AppBottomSheet.show<Quadrant>(
    context,
    title: AppTexts.moveTaskTitle,
    builder: (_) =>
        _MoveQuadrantBody(task: task, current: current, category: category),
  );
}

class _MoveQuadrantBody extends StatefulWidget {
  const _MoveQuadrantBody({
    required this.task,
    required this.current,
    required this.category,
  });

  final Task task;
  final Quadrant current;
  final Category? category;

  @override
  State<_MoveQuadrantBody> createState() => _MoveQuadrantBodyState();
}

class _MoveQuadrantBodyState extends State<_MoveQuadrantBody> {
  late Quadrant _selected = widget.current;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final Category? cat = widget.category;

    Widget option(Quadrant q) {
      final bool selected = _selected == q;
      return Padding(
        padding: EdgeInsets.only(bottom: space.sm),
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          selected: selected,
          child: SurfaceCard(
            key: Key('move_quadrant_${q.name}'),
            color: selected ? colors.soft : null,
            borderColor: selected ? colors.primary : null,
            onTap: () => setState(() => _selected = q),
            child: Row(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(space.sm),
                  decoration: BoxDecoration(
                    color: selected ? colors.card : colors.soft,
                    borderRadius: BorderRadius.circular(space.sm),
                  ),
                  child: Icon(quadrantIcon(q), size: RbSize.iconSmall),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(quadrantName(q), style: text.h3),
                      Text(
                        q == widget.current
                            ? AppTexts.moveCurrent
                            : quadrantHint(q),
                        style: text.small,
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected ? RbIcons.ruleMet : RbIcons.radioOff,
                  color: selected ? colors.primary : colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SurfaceCard(
            color: colors.tint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(widget.task.title, style: text.h3),
                SizedBox(height: space.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppChip(
                    label: cat?.name ?? AppTexts.noCategory,
                    icon: cat == null
                        ? RbIcons.uncategorized
                        : RbIcons.category(cat.iconKey),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: space.md),
          for (final Quadrant q in Quadrant.values) option(q),
          SizedBox(height: space.sm),
          TapShrink(
            child: FilledButton(
              key: const Key('move_confirm'),
              onPressed: () =>
                  Navigator.of(context)
                      .pop(_selected == widget.current ? null : _selected),
              child: const Text(AppTexts.moveConfirm),
            ),
          ),
          TextButton(
            key: const Key('move_cancel'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppTexts.cancel),
          ),
          SurfaceCard(
            color: colors.surfaceAlt,
            child: Text(AppTexts.quadrantMoveNote, style: text.small),
          ),
        ],
      ),
    );
  }
}
