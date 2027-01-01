import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Dialog "Ubah tugas berulang". Null bila dibatalkan.
Future<TaskSeriesScope?> showTaskSeriesScopeDialog(BuildContext context) {
  return showAppDialog<TaskSeriesScope>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => const _TaskSeriesScopeDialog(),
  );
}

class _TaskSeriesScopeDialog extends StatefulWidget {
  const _TaskSeriesScopeDialog();

  @override
  State<_TaskSeriesScopeDialog> createState() => _TaskSeriesScopeDialogState();
}

class _TaskSeriesScopeDialogState extends State<_TaskSeriesScopeDialog> {
  TaskSeriesScope _scope = TaskSeriesScope.all;

  Widget _option(TaskSeriesScope scope, String label) {
    final colors = context.rbColors;
    final bool selected = scope == _scope;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.soft : colors.surfaceAlt,
        borderRadius: RbRadius.card,
        child: InkWell(
          key: Key('task_series_scope_${scope.name}'),
          borderRadius: RbRadius.card,
          onTap: () => setState(() => _scope = scope),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.rbSpace.md,
                vertical: context.rbSpace.xs,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      style: context.rbText.small.copyWith(color: colors.text),
                    ),
                  ),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Dialog(
      backgroundColor: context.rbColors.card,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                AppTexts.editRepeatingTaskTitle,
                style: context.rbText.h3,
              ),
            ),
            SizedBox(height: space.sm),
            Text(AppTexts.editRepeatingTaskBody, style: context.rbText.small),
            SizedBox(height: space.md),
            _option(TaskSeriesScope.all, AppTexts.repeatScopeAll),
            SizedBox(height: space.sm),
            _option(TaskSeriesScope.following, AppTexts.repeatScopeFollowing),
            SizedBox(height: space.lg),
            TapShrink(
              child: FilledButton(
                key: const Key('task_series_scope_continue'),
                onPressed: () => Navigator.of(context).pop(_scope),
                child: const Text(AppTexts.repeatScopeContinue),
              ),
            ),
            SizedBox(height: space.xs),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppTexts.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
