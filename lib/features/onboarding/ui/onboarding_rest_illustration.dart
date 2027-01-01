import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_card.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';

/// Slide 4: jam malam dan contoh notifikasi istirahat yang asli.
class OnboardingRestIllustration extends StatelessWidget {
  const OnboardingRestIllustration({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
  });

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OnboardingReveal(
          progress: progress,
          begin: 0,
          end: 0.4,
          child: Text(
            AppTexts.onboardingDemoClock,
            textAlign: TextAlign.center,
            style: text.timer.copyWith(color: colors.onPrimary),
          ),
        ),
        SizedBox(height: space.md),
        OnboardingReveal(
          progress: progress,
          begin: 0.35,
          end: 0.75,
          child: OnboardingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppTexts.sleepReminderTitle,
                  style: text.small.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(AppTexts.sleepReminderBody, style: text.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
