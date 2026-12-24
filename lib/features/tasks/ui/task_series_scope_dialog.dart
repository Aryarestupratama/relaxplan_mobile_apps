import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Cakupan ubah tugas berulang.
enum TaskSeriesScope { all, following }

/// Dialog "Ubah tugas berulang". Null bila dibatalkan. Belum disambung ke
/// penyimpanan: repository belum bisa mengubah semua kemunculan.
Future<TaskSeriesScope?> showTaskSeriesScopeDialog(BuildContext context) {
  return showDialog<TaskSeriesScope>(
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
        color: selected ? colors.soft : colors.card,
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
                style: context.rbText.h2,
              ),
            ),
            SizedBox(height: space.sm),
            Text(AppTexts.editRepeatingTaskBody, style: context.rbText.small),
            SizedBox(height: space.md),
            _option(TaskSeriesScope.all, AppTexts.repeatScopeAll),
            _option(TaskSeriesScope.following, AppTexts.repeatScopeFollowing),
            SizedBox(height: space.lg),
            FilledButton(
              key: const Key('task_series_scope_continue'),
              onPressed: () => Navigator.of(context).pop(_scope),
              child: const Text(AppTexts.repeatScopeContinue),
            ),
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
