import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Ilustrasi slide 3 (mockup O3): cincin timer 25:00 dan dua pengingat
/// jeda. Hanya gambar; timer sungguhan ada di layar Fokus.
///
/// Adegan satu kali (bukan loop) mengikuti [progress]: cincin tersapu dari
/// kosong sampai terisi, angka timer mendarat, lalu dua pengingat naik
/// bergantian. Tanpa [progress], gambar tampil utuh.
class OnboardingFocusIllustration extends StatelessWidget {
  const OnboardingFocusIllustration({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
  });

  final Animation<double> progress;

  /// Bagian cincin yang terisi pada gambar.
  static const double filled = 0.85;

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
              AnimatedBuilder(
                animation: progress,
                builder: (BuildContext context, Widget? _) {
                  final double sweep = onboardingSpan(
                    progress.value,
                    0,
                    0.70,
                    RbMotion.appear,
                  );
                  return SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: filled * sweep,
                      strokeWidth: RbSize.onboardingDialStroke,
                      strokeCap: StrokeCap.round,
                      backgroundColor: colors.border,
                      color: colors.primary,
                    ),
                  );
                },
              ),
              OnboardingReveal(
                progress: progress,
                begin: 0.08,
                end: 0.36,
                dy: 0,
                scaleFrom: 0.8,
                curve: RbMotion.land,
                child: Text(
                  AppTexts.onboardingDemoTimer,
                  style: context.rbText.h2,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: space.lg),
        OnboardingReveal(
          progress: progress,
          begin: 0.56,
          end: 0.80,
          child: AppChip(
            label: AppTexts.onboardingDemoWater,
            icon: RbIcons.water,
            background: colors.card,
          ),
        ),
        SizedBox(height: space.sm),
        OnboardingReveal(
          progress: progress,
          begin: 0.68,
          end: 0.92,
          child: AppChip(
            label: AppTexts.onboardingDemoStretch,
            icon: RbIcons.stretch,
            background: colors.card,
          ),
        ),
      ],
    );
  }
}
