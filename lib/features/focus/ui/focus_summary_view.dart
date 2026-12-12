import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/focus_labels.dart';
import 'package:relaxplan/features/focus/ui/focus_task_card.dart';

/// Fokus: ringkasan sesi (SCR-P30). Nada hangat tanpa rasa bersalah
/// (RULE-P046): sesi yang dihentikan lebih awal tetap disambut baik, tanpa
/// perbandingan dan tanpa target.
class FocusSummaryView extends ConsumerWidget {
  const FocusSummaryView({
    super.key,
    required this.result,
    required this.onFinish,
  });

  final FocusResult result;

  /// Menutup layar Fokus.
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.sm,
          space.screenPadding,
          space.screenPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: RbSize.summaryIconCircle,
                          height: RbSize.summaryIconCircle,
                          decoration: BoxDecoration(
                            color: colors.softMint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            RbIcons.check,
                            color: colors.primary,
                            size: RbSize.summaryIconCircle / 2,
                          ),
                        ),
                      ),
                      SizedBox(height: space.sectionGap),
                      Semantics(
                        header: true,
                        child: Text(
                          result.completed
                              ? AppTexts.focusDoneTitle
                              : AppTexts.focusStoppedTitle,
                          style: text.h2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: space.sm),
                      Text(
                        result.completed
                            ? AppTexts.focusDoneBody
                            : AppTexts.focusStoppedBody,
                        style: text.body.copyWith(color: colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: space.md),
                      Text(
                        AppTexts.focusSummaryDuration(
                          FocusLabels.duration(result.actualSeconds),
                        ),
                        key: const Key('focus_summary_duration'),
                        style: text.h3,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: space.sectionGap),
                      FocusTaskCard(taskId: result.taskId),
                    ],
                  ),
                ),
              ),
            ),
            FilledButton(
              key: const Key('focus_finish_button'),
              onPressed: () {
                ref.read(focusControllerProvider.notifier).dismissSummary();
                onFinish();
              },
              child: const Text(AppTexts.focusFinish),
            ),
            SizedBox(height: space.sm),
            OutlinedButton(
              key: const Key('focus_again_button'),
              onPressed: () =>
                  ref.read(focusControllerProvider.notifier).dismissSummary(),
              child: const Text(AppTexts.focusAgain),
            ),
          ],
        ),
      ),
    );
  }
}
