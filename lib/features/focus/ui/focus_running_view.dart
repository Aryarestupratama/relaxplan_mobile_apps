import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/focus_current_task_card.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Fokus: timer berjalan (SCR-P28). Sisa waktu dihitung dari cap waktu mulai
/// dan jam sistem (RULE-P075). Menutup layar tidak menghentikan sesi; hanya
/// "Hentikan sesi" yang mengakhirinya, dan sesi yang waktunya habis dicatat
/// otomatis begitu layar melihatnya.
class FocusRunningView extends ConsumerWidget {
  const FocusRunningView({super.key, required this.session});

  final ActiveFocus session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final FocusController controller = ref.read(
      focusControllerProvider.notifier,
    );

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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      CountdownBuilder(
                        until: session.endsAt,
                        now: ref.watch(clockProvider),
                        builder: (BuildContext context, Duration remaining) {
                          if (remaining == Duration.zero) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (context.mounted) {
                                unawaited(controller.completeIfDue());
                              }
                            });
                          }
                          return FocusTimerDial(
                            remaining: remaining,
                            plannedSeconds: session.plannedSeconds,
                            caption: AppTexts.focusRemainingCaption,
                            showKnob: true,
                          );
                        },
                      ),
                      SizedBox(height: space.sectionGap),
                      FocusCurrentTaskCard(taskId: session.taskId),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: space.md),
            Text(
              AppTexts.focusRunningHint,
              style: text.body.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: space.md),
            // Jeda dan lompat ke sesi berikutnya ada di mockup 18 tetapi
            // belum didefinisikan (OQ-P63); sementara hanya Hentikan.
            Center(
              child: IconButton.outlined(
                key: const Key('focus_stop_button'),
                tooltip: AppTexts.focusStop,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(RbSize.focusSideButton),
                  foregroundColor: colors.primary,
                  side: BorderSide(
                    color: colors.border,
                    width: RbSize.borderWidth,
                  ),
                ),
                onPressed: () async {
                  final bool stopped = await controller.stop();
                  if (!stopped &&
                      context.mounted &&
                      ref.read(focusControllerProvider) is FocusRunning) {
                    Snack.show(context, AppTexts.focusStopFailed);
                  }
                },
                icon: const Icon(RbIcons.stop, size: RbSize.icon),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
