import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Ilustrasi slide 3 (mockup O3): cincin timer 25:00 dan dua pengingat
/// jeda. Hanya gambar; timer sungguhan ada di layar Fokus.
class OnboardingFocusIllustration extends StatelessWidget {
  const OnboardingFocusIllustration({super.key});

  /// Bagian cincin yang terisi pada gambar.
  static const double _filled = 0.85;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: RbSize.onboardingDial,
          height: RbSize.onboardingDial,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: _filled,
                  strokeWidth: RbSize.onboardingDialStroke,
                  backgroundColor: colors.border,
                  color: colors.primary,
                ),
              ),
              Text(AppTexts.onboardingDemoTimer, style: context.rbText.h2),
            ],
          ),
        ),
        SizedBox(height: space.lg),
        AppChip(
          label: AppTexts.onboardingDemoWater,
          icon: RbIcons.water,
          background: colors.card,
        ),
        SizedBox(height: space.sm),
        AppChip(
          label: AppTexts.onboardingDemoStretch,
          icon: RbIcons.stretch,
          background: colors.card,
        ),
      ],
    );
  }
}
