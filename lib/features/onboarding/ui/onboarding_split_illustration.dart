import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ilustrasi slide 2 (mockup O2): contoh "Saran AI" berisi porsi lima hari
/// dan tombol Terapkan (hanya gambar, bukan kontrol).
class OnboardingSplitIllustration extends StatelessWidget {
  const OnboardingSplitIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SurfaceCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: AppChip(
              label: AppTexts.splitAiLabel,
              icon: RbIcons.ai,
              background: colors.softLavender,
            ),
          ),
          SizedBox(height: space.sm),
          Text(
            AppTexts.onboardingDemoPlanTitle,
            style: text.small.copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: space.sm),
          Row(
            children: <Widget>[
              for (int i = 0; i < 5; i++) ...<Widget>[
                if (i > 0) SizedBox(width: space.xs),
                Expanded(child: _DayCell(label: SplitLabels.shortDays[i])),
              ],
            ],
          ),
          SizedBox(height: space.sm),
          Text(AppTexts.onboardingDemoStep1, style: text.caption),
          Text(AppTexts.onboardingDemoStep2, style: text.caption),
          SizedBox(height: space.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: space.lg,
                vertical: space.sm,
              ),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: RbRadius.pill,
              ),
              child: Text(
                AppTexts.splitApply,
                style: text.caption.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Container(
      padding: EdgeInsets.symmetric(vertical: space.xs),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.input,
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: text.caption.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(AppTexts.onboardingDemoPercent, style: text.caption),
        ],
      ),
    );
  }
}
