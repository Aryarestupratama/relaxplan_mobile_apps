import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';

/// Panel lavender berisi penanda satu slide Onboarding (SCR-P02, mockup
/// Onboarding ulang): lingkaran putih berikon di tengah. Ikon ini
/// **sementara** menggantikan ilustrasi sampai founder memutuskan gambarnya
/// (OQ-P75); ilustrasi lama (`Onboarding*Illustration`) masih ada di
/// folder ini tetapi tidak dipakai. Dekoratif, jadi disembunyikan dari
/// pembaca layar.
class OnboardingPanel extends StatelessWidget {
  const OnboardingPanel({required this.kind, super.key});

  final OnboardingSlideKind kind;

  IconData _icon() {
    switch (kind) {
      case OnboardingSlideKind.tasks:
        return RbIcons.onboardingTasks;
      case OnboardingSlideKind.split:
        return RbIcons.onboardingSplit;
      case OnboardingSlideKind.focus:
        return RbIcons.focus;
      case OnboardingSlideKind.rest:
        return RbIcons.onboardingRest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: RbSize.onboardingPanelAspect,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.softLavender,
            borderRadius: RbRadius.panel,
          ),
          child: Center(
            child: Container(
              width: RbSize.onboardingPlaceholderCircle,
              height: RbSize.onboardingPlaceholderCircle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.card,
              ),
              child: Icon(_icon(), size: RbSize.icon, color: colors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
