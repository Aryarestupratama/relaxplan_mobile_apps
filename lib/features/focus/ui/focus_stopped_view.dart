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
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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
      // Isi di tengah layar (mockup 26); tetap bisa digulir pada teks besar.
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(space.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: LandIn(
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
              ),
              Staggered(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(top: space.sectionGap),
                    child: Semantics(
                      header: true,
                      child: Text(
                        AppTexts.focusStoppedTitle,
                        style: text.h2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: space.sm),
                    child: Text(
                      bodyFor(result),
                      key: const Key('focus_stopped_body'),
                      style: text.small.copyWith(color: colors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              SizedBox(height: space.xl),
              TapShrink(
                child: FilledButton(
                  key: const Key('focus_again_button'),
                  style: FilledButton.styleFrom(
                    elevation: 4,
                    shadowColor: colors.primary,
                  ),
                  onPressed: () => unawaited(
                    ref.read(focusControllerProvider.notifier).continueFocus(),
                  ),
                  child: const Text(AppTexts.focusAgain),
                ),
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
