import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_focus_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_rest_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_split_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_tasks_illustration.dart';

/// Panel pastel berisi ilustrasi satu slide Onboarding (SCR-P02, mockup
/// O1 s.d. O4): satu warna pastel per slide dan potongan tampilan aplikasi
/// di tengahnya. Dekoratif, jadi disembunyikan dari pembaca layar.
///
/// Isi tidak mengikuti skala teks sistem (dekoratif, tak dibaca pembaca
/// layar; teks judul dan keterangan di bawahnya tetap mengikuti), dan
/// diskalakan turun bila ruang kurang, sehingga tidak pernah meluap.
class OnboardingPanel extends StatelessWidget {
  const OnboardingPanel({required this.kind, super.key});

  final OnboardingSlideKind kind;

  Color _background(RbColors colors) {
    switch (kind) {
      case OnboardingSlideKind.tasks:
        return colors.softLavender;
      case OnboardingSlideKind.split:
        return colors.softSky;
      case OnboardingSlideKind.focus:
        return colors.softMint;
      case OnboardingSlideKind.rest:
        return colors.softPeach;
    }
  }

  Widget _illustration() {
    switch (kind) {
      case OnboardingSlideKind.tasks:
        return const OnboardingTasksIllustration();
      case OnboardingSlideKind.split:
        return const OnboardingSplitIllustration();
      case OnboardingSlideKind.focus:
        return const OnboardingFocusIllustration();
      case OnboardingSlideKind.rest:
        return const OnboardingRestIllustration();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return ExcludeSemantics(
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: AspectRatio(
          aspectRatio: RbSize.onboardingPanelAspect,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _background(colors),
              borderRadius: RbRadius.panel,
            ),
            child: Padding(
              padding: const EdgeInsets.all(RbSize.onboardingPanelInset),
              child: LayoutBuilder(
                builder: (context, BoxConstraints box) => Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: box.maxWidth,
                      child: _illustration(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
