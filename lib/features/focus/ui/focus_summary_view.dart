import 'dart:async';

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
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';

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

  static String _title(FocusResult r) {
    if (r.isBreak) {
      return AppTexts.focusBreakDoneTitle;
    }
    return r.completed ? AppTexts.focusDoneTitle : AppTexts.focusStoppedTitle;
  }

  static String _body(FocusResult r) {
    if (r.isBreak) {
      return AppTexts.focusBreakDoneBody;
    }
    return r.completed ? AppTexts.focusDoneBody : AppTexts.focusStoppedBody;
  }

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
                          _title(result),
                          style: text.h2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: space.sm),
                      Text(
                        _body(result),
                        style: text.body.copyWith(color: colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      if (!result.isBreak) ...<Widget>[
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
                      ] else ...<Widget>[
                        SizedBox(height: space.sectionGap),
                        const LifestyleNote(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (result.isBreak)
              FilledButton(
                key: const Key('focus_continue_button'),
                onPressed: () => unawaited(
                  ref.read(focusControllerProvider.notifier).continueFocus(),
                ),
                child: const Text(AppTexts.focusContinue),
              )
            else ...<Widget>[
              FilledButton(
                key: const Key('focus_break_button'),
                onPressed: () => unawaited(
                  ref.read(focusControllerProvider.notifier).startBreak(),
                ),
                child: const Text(AppTexts.focusStartBreak),
              ),
              SizedBox(height: space.sm),
              OutlinedButton(
                key: const Key('focus_again_button'),
                onPressed: () => unawaited(
                  ref.read(focusControllerProvider.notifier).continueFocus(),
                ),
                child: const Text(AppTexts.focusAgain),
              ),
            ],
            SizedBox(height: space.sm),
            TextButton(
              key: const Key('focus_finish_button'),
              onPressed: () {
                ref.read(focusControllerProvider.notifier).dismissSummary();
                onFinish();
              },
              child: const Text(AppTexts.focusFinish),
            ),
          ],
        ),
      ),
    );
  }
}
