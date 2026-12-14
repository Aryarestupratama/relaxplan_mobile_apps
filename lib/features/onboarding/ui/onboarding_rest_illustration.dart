import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ilustrasi slide 4 (mockup O4): bulan, satu pengingat istirahat, dan satu
/// kalimat penyemangat. Nadanya saran, tanpa menghakimi (RULE-P046).
class OnboardingRestIllustration extends StatelessWidget {
  const OnboardingRestIllustration({super.key});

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
        SizedBox(height: space.lg),
        SurfaceCard(
          child: Row(
            children: <Widget>[
              Container(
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
        SizedBox(height: space.sm),
        Padding(
          padding: EdgeInsets.only(left: space.xl),
          child: SurfaceCard(
            child: Text(AppTexts.onboardingDemoKind, style: text.caption),
          ),
        ),
      ],
    );
  }
}
