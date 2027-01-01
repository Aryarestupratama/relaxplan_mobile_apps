import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_card.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';

/// Slide 2: satu tugas dipecah AI menjadi porsi harian berjam.
class OnboardingSplitIllustration extends StatelessWidget {
  const OnboardingSplitIllustration({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
  });

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    const List<(String, String)> steps = <(String, String)>[
      (AppTexts.onboardingDemoTime1, AppTexts.onboardingDemoStep1),
      (AppTexts.onboardingDemoTime2, AppTexts.onboardingDemoStep2),
      (AppTexts.onboardingDemoTime3, AppTexts.onboardingDemoStep3),
    ];
    final TextStyle title = text.small.copyWith(fontWeight: FontWeight.w700);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OnboardingReveal(
          progress: progress,
          begin: 0,
          end: 0.3,
          child: OnboardingCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(AppTexts.onboardingDemoTask1, style: title),
                Text(AppTexts.onboardingDemoInfo1, style: text.caption),
              ],
            ),
          ),
        ),
        for (int i = 0; i < steps.length; i++)
          OnboardingReveal(
            progress: progress,
            begin: 0.25 + i * 0.18,
            end: 0.55 + i * 0.18,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    width: space.lg,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        // Garis waktu; berhenti di titik terakhir.
                        Column(
                          children: <Widget>[
                            Expanded(
                              child: Container(width: 1, color: colors.border),
                            ),
                            Expanded(
                              child: Container(
                                width: 1,
                                color: i == steps.length - 1
                                    ? null
                                    : colors.border,
                              ),
                            ),
                          ],
                        ),
                        CircleAvatar(
                          radius: 4,
                          backgroundColor: colors.primary,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: space.sm),
                      child: OnboardingCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(steps[i].$1, style: text.caption),
                            Text(steps[i].$2, style: title),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
