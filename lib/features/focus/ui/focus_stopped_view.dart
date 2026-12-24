import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

/// Fokus: sesi dihentikan lebih awal (SCR-P30; mockup 26). Nada hangat tanpa
/// rasa bersalah (RULE-P046): hanya menyebut menit yang sudah terpakai, tanpa
/// perbandingan dan tanpa target. Sesi yang selesai memakai
/// `FocusSummaryView`.
class FocusStoppedView extends ConsumerWidget {
  const FocusStoppedView({super.key, required this.result});

  final FocusResult result;

  /// Kalimat pendek di bawah judul; di bawah semenit memakai kalimat umum
  /// supaya tidak terdengar seperti hitungan kegagalan.
  static String bodyFor(FocusResult r) {
    final int minutes = r.actualSeconds ~/ Duration.secondsPerMinute;
    return minutes < 1
        ? AppTexts.focusStoppedBody
        : AppTexts.focusStoppedBodyMinutes(minutes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.xl,
          space.screenPadding,
          space.screenPadding,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LandIn(
                      child: Container(
                        width: RbSize.stoppedIconCircle,
                        height: RbSize.stoppedIconCircle,
                        decoration: BoxDecoration(
                          color: colors.soft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          RbIcons.breakTime,
                          color: colors.primary,
                          size: RbSize.stoppedIconCircle / 2,
                        ),
                      ),
                    ),
                    Staggered(
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(top: space.sectionGap),
                          child: Semantics(
                            header: true,
                            child: Text(
                              AppTexts.focusStoppedTitle,
                              style: text.h2,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(top: space.sm),
                          child: Text(
                            bodyFor(result),
                            key: const Key('focus_stopped_body'),
                            style: text.small.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: space.lg),
              FilledButton(
                key: const Key('focus_again_button'),
                onPressed: () => unawaited(
                  ref.read(focusControllerProvider.notifier).continueFocus(),
                ),
                child: const Text(AppTexts.focusAgain),
              ),
              SizedBox(height: space.sm),
              TextButton(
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
      ),
    );
  }
}
