import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ilustrasi slide 1 (mockup O1): tiga tugas contoh berlabel dan satu tugas
/// selesai. Tanpa data pengguna; teksnya dari bank teks.
class OnboardingTasksIllustration extends StatelessWidget {
  const OnboardingTasksIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _TaskRow(
          title: AppTexts.onboardingDemoTask1,
          tag: AppTexts.onboardingDemoTag1,
          tagColor: colors.softPeach,
        ),
        SizedBox(height: space.sm),
        _TaskRow(
          title: AppTexts.onboardingDemoTask2,
          tag: AppTexts.onboardingDemoTag2,
          tagColor: colors.softLavender,
        ),
        SizedBox(height: space.sm),
        _TaskRow(
          title: AppTexts.onboardingDemoTask3,
          tag: AppTexts.onboardingDemoTag3,
          tagColor: colors.softMint,
        ),
        SizedBox(height: space.md),
        Align(
          alignment: Alignment.centerRight,
          child: SurfaceCard(
            color: colors.softMint,
            padding: EdgeInsets.symmetric(
              horizontal: space.md,
              vertical: space.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: RbSize.checkbox,
                  height: RbSize.checkbox,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    RbIcons.check,
                    size: RbSize.iconSmall,
                    color: colors.onPrimary,
                  ),
                ),
                SizedBox(width: space.sm),
                Text(
                  AppTexts.onboardingDemoDone,
                  style: context.rbText.small.copyWith(
                    decoration: TextDecoration.lineThrough,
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

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.title,
    required this.tag,
    required this.tagColor,
  });

  final String title;
  final String tag;
  final Color tagColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return SurfaceCard(
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.sm),
      child: Row(
        children: <Widget>[
          Container(
            width: RbSize.checkbox,
            height: RbSize.checkbox,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.inputBorder,
                width: RbSize.borderWidth,
              ),
            ),
          ),
          SizedBox(width: space.sm),
          Expanded(
            child: Text(
              title,
              style: context.rbText.small.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: space.sm),
          AppChip(label: tag, background: tagColor),
        ],
      ),
    );
  }
}
