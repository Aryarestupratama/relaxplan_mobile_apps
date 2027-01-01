import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_card.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';

/// Slide 1: dua tugas aktif dan satu tugas selesai (contoh, bukan data).
class OnboardingTasksIllustration extends StatelessWidget {
  const OnboardingTasksIllustration({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
  });

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    final TextStyle title = text.small.copyWith(fontWeight: FontWeight.w700);

    Widget row(int i, String name, String info, {bool done = false}) {
      return Padding(
        padding: EdgeInsets.only(
          top: i == 0 ? 0 : space.sm,
          left: i == 0 ? 0 : space.sm,
          right: i == 0 ? 0 : space.sm,
        ),
        child: OnboardingReveal(
          progress: progress,
          begin: i * 0.18,
          end: i * 0.18 + 0.4,
          child: Opacity(
            opacity: done ? 0.75 : 1,
            child: OnboardingCard(
              child: Row(
                children: <Widget>[
                  Icon(
                    done ? RbIcons.ruleMet : RbIcons.ruleUnmet,
                    size: RbSize.checkbox,
                    color: done ? colors.primary : colors.inputBorder,
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          style: done
                              ? title.copyWith(
                                  color: colors.textMuted,
                                  decoration: TextDecoration.lineThrough,
                                )
                              : title,
                        ),
                        Text(info, style: text.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        row(0, AppTexts.onboardingDemoTask1, AppTexts.onboardingDemoInfo1),
        row(1, AppTexts.onboardingDemoTask2, AppTexts.onboardingDemoInfo2),
        row(
          2,
          AppTexts.onboardingDemoDone,
          AppTexts.onboardingDemoDoneInfo,
          done: true,
        ),
      ],
    );
  }
}
