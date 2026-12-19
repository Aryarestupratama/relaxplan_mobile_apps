import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/focus_summary_stats.dart';
import 'package:relaxplan/features/focus/ui/focus_summary_task_card.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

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
                      // Lingkaran mendarat, lalu centang tergambar (tanpa
                      // haptic), lalu teks dan kartu muncul bergantian.
                      Center(
                        child: LandIn(
                          child: Container(
                            width: RbSize.summaryIconCircle,
                            height: RbSize.summaryIconCircle,
                            decoration: BoxDecoration(
                              color: colors.softMint,
                              borderRadius: RbRadius.card,
                            ),
                            alignment: Alignment.center,
                            child: const DrawnCheck(
                              size: RbSize.summaryIconCircle / 2,
                              delay: Duration(milliseconds: 250),
                              haptic: false,
                            ),
                          ),
                        ),
                      ),
                      Staggered(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(top: space.sectionGap),
                            child: Semantics(
                              header: true,
                              child: Text(
                                _title(result),
                                style: text.h2,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: space.sm),
                            child: Text(
                              _body(result),
                              style: text.body.copyWith(
                                color: colors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          if (!result.isBreak) ...<Widget>[
                            Padding(
                              padding: EdgeInsets.only(top: space.sectionGap),
                              child: FocusSummaryStats(result: result),
                            ),
                            FocusSummaryTaskCard(taskId: result.taskId),
                            // Jeda (FR-P024) tetap ditawarkan (OQ-P65).
                            Padding(
                              padding: EdgeInsets.only(top: space.sm),
                              child: Center(
                                child: TextButton.icon(
                                  key: const Key('focus_break_button'),
                                  onPressed: () => unawaited(
                                    ref
                                        .read(focusControllerProvider.notifier)
                                        .startBreak(),
                                  ),
                                  icon: const Icon(RbIcons.navFocus),
                                  label: const Text(AppTexts.focusStartBreak),
                                ),
                              ),
                            ),
                          ] else
                            Padding(
                              padding: EdgeInsets.only(top: space.sectionGap),
                              child: const LifestyleNote(),
                            ),
                        ],
                      ),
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
            else
              FilledButton(
                key: const Key('focus_again_button'),
                onPressed: () => unawaited(
                  ref.read(focusControllerProvider.notifier).continueFocus(),
                ),
                child: const Text(AppTexts.focusNextSession),
              ),
            SizedBox(height: space.sm),
            if (result.isBreak)
              TextButton(
                key: const Key('focus_finish_button'),
                onPressed: () {
                  ref.read(focusControllerProvider.notifier).dismissSummary();
                  onFinish();
                },
                child: const Text(AppTexts.focusFinish),
              )
            else
              OutlinedButton(
                key: const Key('focus_finish_button'),
                onPressed: () {
                  ref.read(focusControllerProvider.notifier).dismissSummary();
                  context.go(AppRoutes.home);
                },
                child: const Text(AppTexts.focusBackHome),
              ),
          ],
        ),
      ),
    );
  }
}
