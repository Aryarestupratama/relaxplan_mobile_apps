import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/break_reminder_card.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Fokus: istirahat (SCR-P29, FR-P024; mockup 19: panel mint berisi cincin
/// yang menyusut, lalu tiga kartu). Tiga kartu pengingat (minum, regang,
/// mata) hanya penanda tampilan yang opsional; "Lanjut fokus" dan
/// "Perpanjang 5 menit" selalu tersedia dan tidak ada yang dipaksa.
/// Sisa waktu dihitung dari cap waktu (RULE-P075), dan istirahat yang waktunya
/// habis dicatat otomatis begitu layar melihatnya.
class FocusBreakView extends ConsumerStatefulWidget {
  const FocusBreakView({super.key, required this.session});

  final ActiveFocus session;

  @override
  ConsumerState<FocusBreakView> createState() => _FocusBreakViewState();
}

class _FocusBreakViewState extends ConsumerState<FocusBreakView> {
  final Set<String> _marked = <String>{};

  void _toggle(String key) {
    setState(() {
      if (!_marked.remove(key)) {
        _marked.add(key);
      }
    });
  }

  Future<void> _continue() async {
    final bool ok = await ref
        .read(focusControllerProvider.notifier)
        .continueFocus();
    if (!ok && mounted && ref.read(focusControllerProvider) is FocusRunning) {
      Snack.show(context, AppTexts.focusStartFailed);
    }
  }

  Future<void> _extend() async {
    final bool ok = await ref
        .read(focusControllerProvider.notifier)
        .extendBreak();
    if (!ok && mounted && ref.read(focusControllerProvider) is FocusRunning) {
      Snack.show(context, AppTexts.focusStartFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final ActiveFocus session = widget.session;
    final FocusController controller = ref.read(
      focusControllerProvider.notifier,
    );

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Panel mint menyatu dengan bar atas (mockup 19).
                  Container(
                    padding: EdgeInsets.symmetric(vertical: space.lg),
                    decoration: BoxDecoration(
                      color: colors.softMint,
                      borderRadius: RbRadius.panelBottom,
                    ),
                    child: Center(
                      child: CountdownBuilder(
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
                            depleting: true,
                            track: colors.card,
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      space.screenPadding,
                      space.sectionGap,
                      space.screenPadding,
                      space.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(AppTexts.focusBreakHint, style: text.h2),
                        ),
                        SizedBox(height: space.xs),
                        Text(
                          AppTexts.focusBreakHintBody,
                          style: text.body.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        SizedBox(height: space.md),
                        BreakReminderCard(
                          key: const Key('break_card_water'),
                          icon: RbIcons.water,
                          iconBackground: colors.softSky,
                          title: AppTexts.focusBreakWaterTitle,
                          body: AppTexts.focusBreakWaterBody,
                          checked: _marked.contains('water'),
                          onChanged: () => _toggle('water'),
                        ),
                        SizedBox(height: space.cardGap),
                        BreakReminderCard(
                          key: const Key('break_card_stretch'),
                          icon: RbIcons.stretch,
                          iconBackground: colors.softLavender,
                          title: AppTexts.focusBreakStretchTitle,
                          body: AppTexts.focusBreakStretchBody,
                          checked: _marked.contains('stretch'),
                          onChanged: () => _toggle('stretch'),
                        ),
                        SizedBox(height: space.cardGap),
                        BreakReminderCard(
                          key: const Key('break_card_eyes'),
                          icon: RbIcons.eyeRest,
                          iconBackground: colors.softPeach,
                          title: AppTexts.focusBreakEyesTitle,
                          body: AppTexts.focusBreakEyesBody,
                          checked: _marked.contains('eyes'),
                          onChanged: () => _toggle('eyes'),
                        ),
                        SizedBox(height: space.md),
                        const LifestyleNote(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.sm,
              space.screenPadding,
              space.screenPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilledButton(
                  key: const Key('focus_continue_button'),
                  onPressed: _continue,
                  child: const Text(AppTexts.focusContinue),
                ),
                TextButton(
                  key: const Key('focus_extend_button'),
                  onPressed: _extend,
                  child: const Text(AppTexts.focusExtend),
                ),
                Text(
                  AppTexts.focusBreakFree,
                  style: text.small.copyWith(color: colors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
