import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ilustrasi slide 4 (mockup O4): bulan, satu pengingat istirahat, dan satu
/// kalimat penyemangat. Nadanya saran, tanpa menghakimi (RULE-P046).
///
/// Adegan satu kali (bukan loop) mengikuti [progress]: bulan mendarat sambil
/// berputar pelan, kartu pengingat naik dan lonceng bergetar sekali, lalu
/// kalimat penyemangat bergeser masuk. Bintang berkedip ada di
/// `OnboardingPanel`. Tanpa [progress], gambar tampil utuh.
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
        Center(
          child: AnimatedBuilder(
            animation: progress,
            builder: (BuildContext context, Widget? child) {
              final double turn = onboardingSpan(
                progress.value,
                0,
                0.40,
                RbMotion.appear,
              );
              return Transform.rotate(angle: -0.5 * (1 - turn), child: child);
            },
            child: OnboardingReveal(
              progress: progress,
              begin: 0,
              end: 0.40,
              dy: 0,
              scaleFrom: 0.6,
              curve: RbMotion.land,
              child: Container(
                width: RbSize.categoryIconCircle,
                height: RbSize.categoryIconCircle,
                decoration: BoxDecoration(
                  color: colors.card,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  RbIcons.sleep,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: space.lg),
        OnboardingReveal(
          progress: progress,
          begin: 0.30,
          end: 0.60,
          dy: 18,
          child: SurfaceCard(
            child: Row(
              children: <Widget>[
                AnimatedBuilder(
                  animation: progress,
                  builder: (BuildContext context, Widget? child) {
                    // Getar lonceng satu kali, meredam ke diam.
                    final double p = onboardingSpan(progress.value, 0.55, 0.82);
                    final double angle =
                        math.sin(p * math.pi * 4) * 0.35 * (1 - p);
                    return Transform.rotate(
                      angle: angle,
                      alignment: Alignment.topCenter,
                      child: child,
                    );
                  },
                  child: Container(
                    width: RbSize.checkbox + space.sm,
                    height: RbSize.checkbox + space.sm,
                    decoration: BoxDecoration(
                      color: colors.softPeach,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      RbIcons.bell,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                  ),
                ),
                SizedBox(width: space.sm),
                Expanded(
                  child: Text(
                    AppTexts.onboardingDemoRest,
                    style: text.small.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: space.sm),
        Padding(
          padding: EdgeInsets.only(left: space.xl),
          child: OnboardingReveal(
            progress: progress,
            begin: 0.58,
            end: 0.88,
            dx: 20,
            dy: 0,
            child: SurfaceCard(
              child: Text(AppTexts.onboardingDemoKind, style: text.caption),
            ),
          ),
        ),
      ],
    );
  }
}
