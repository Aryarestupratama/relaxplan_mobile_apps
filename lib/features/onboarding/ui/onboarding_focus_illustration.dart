import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_card.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';

/// Slide 3: cincin timer dan tugas yang sedang dikerjakan.
class OnboardingFocusIllustration extends StatelessWidget {
  const OnboardingFocusIllustration({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
  });

  final Animation<double> progress;

  /// Bagian cincin yang terisi pada gambar.
  static const double filled = 0.72;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: RbSize.onboardingDial,
          height: RbSize.onboardingDial,
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(color: colors.card, shape: BoxShape.circle),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              AnimatedBuilder(
                animation: progress,
                builder: (BuildContext context, Widget? _) => SizedBox.expand(
                  child: CircularProgressIndicator(
                    value:
                        filled *
                        onboardingSpan(progress.value, 0, 0.7, RbMotion.appear),
                    strokeWidth: RbSize.onboardingDialStroke,
                    strokeCap: StrokeCap.round,
                    backgroundColor: colors.surfaceAlt,
                    color: colors.primary,
                  ),
                ),
              ),
              Text(AppTexts.onboardingDemoTimer, style: text.h1),
            ],
          ),
        ),
        SizedBox(height: space.md),
        OnboardingReveal(
          progress: progress,
          begin: 0.55,
          end: 0.9,
          child: SizedBox(
            width: double.infinity,
            child: OnboardingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppTexts.onboardingDemoTask1,
                    style: text.small.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(AppTexts.onboardingDemoStep2, style: text.caption),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
