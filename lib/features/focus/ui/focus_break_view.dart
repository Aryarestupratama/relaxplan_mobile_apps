import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/break_reminder_card.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

/// Fokus: istirahat (SCR-P29, FR-P024; mockup 27: cincin yang menyusut di
/// latar lavender muda, lalu tiga kartu). Tiga kartu pengingat (minum, regang,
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
                  // Cincin di atas latar lavender muda (mockup 27).
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: space.lg),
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
                            caption: session.kind == FocusKind.longBreak
                                ? AppTexts.focusKindLong
                                : AppTexts.focusKindShort,
                            depleting: true,
                            showKnob: true,
                            track: colors.soft,
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      space.screenPadding,
                      space.md,
                      space.screenPadding,
                      space.md,
                    ),
                    // Judul dan tiga kartu muncul bergantian sekali saat
                    // istirahat dimulai (TASK-P147).
                    child: Staggered(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(bottom: space.sm),
                          child: Semantics(
                            header: true,
                            child: Text(
                              AppTexts.focusBreakHint,
                              style: text.h3,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(bottom: space.cardGap),
                          child: BreakReminderCard(
                            key: const Key('break_card_water'),
                            icon: RbIcons.water,
                            title: AppTexts.focusBreakWaterTitle,
                            checked: _marked.contains('water'),
                            onChanged: () => _toggle('water'),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(bottom: space.cardGap),
                          child: BreakReminderCard(
                            key: const Key('break_card_stretch'),
                            icon: RbIcons.stretch,
                            title: AppTexts.focusBreakStretchTitle,
                            checked: _marked.contains('stretch'),
                            onChanged: () => _toggle('stretch'),
                          ),
                        ),
                        BreakReminderCard(
                          key: const Key('break_card_eyes'),
                          icon: RbIcons.eyeRest,
                          title: AppTexts.focusBreakEyesTitle,
                          checked: _marked.contains('eyes'),
                          onChanged: () => _toggle('eyes'),
                        ),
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
