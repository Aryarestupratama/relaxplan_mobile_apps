import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ilustrasi slide 1 (mockup O1): tiga tugas contoh berlabel dan satu tugas
/// selesai. Tanpa data pengguna; teksnya dari bank teks.
///
/// Adegan satu kali (bukan loop) mengikuti [progress]: tiga baris muncul
/// bergantian, lalu kartu "Kirim tugas" mendarat, centangnya tergambar, dan
/// coretnya memanjang. Tanpa [progress], gambar tampil utuh.
class OnboardingTasksIllustration extends StatelessWidget {
  const OnboardingTasksIllustration({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
  });

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        OnboardingReveal(
          progress: progress,
          begin: 0,
          end: 0.28,
          child: _TaskRow(
            title: AppTexts.onboardingDemoTask1,
            tag: AppTexts.onboardingDemoTag1,
            tagColor: colors.softPeach,
          ),
        ),
        SizedBox(height: space.sm),
        OnboardingReveal(
          progress: progress,
          begin: 0.12,
          end: 0.40,
          child: _TaskRow(
            title: AppTexts.onboardingDemoTask2,
            tag: AppTexts.onboardingDemoTag2,
            tagColor: colors.softLavender,
          ),
        ),
        SizedBox(height: space.sm),
        OnboardingReveal(
          progress: progress,
          begin: 0.24,
          end: 0.52,
          child: _TaskRow(
            title: AppTexts.onboardingDemoTask3,
            tag: AppTexts.onboardingDemoTag3,
            tagColor: colors.softMint,
          ),
        ),
        SizedBox(height: space.md),
        Align(
          alignment: Alignment.centerRight,
          child: OnboardingReveal(
            progress: progress,
            begin: 0.52,
            end: 0.76,
            dx: 28,
            dy: 0,
            scaleFrom: 0.85,
            curve: RbMotion.land,
            child: _DoneCard(progress: progress),
          ),
        ),
      ],
    );
  }
}

/// Kartu tugas selesai: lingkaran terisi, centang tergambar, lalu coret.
class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final TextStyle style = context.rbText.small;

    return SurfaceCard(
      color: colors.softMint,
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.sm),
      child: AnimatedBuilder(
        animation: progress,
        builder: (BuildContext context, Widget? _) {
          final double t = progress.value;
          final double fill = onboardingSpan(t, 0.60, 0.74, RbMotion.land);
          final double check = onboardingSpan(t, 0.70, 0.90, RbMotion.appear);
          final double strike = onboardingSpan(t, 0.82, 1, RbMotion.appear);

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: RbSize.checkbox,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.inputBorder,
                          width: RbSize.borderWidth,
                        ),
                      ),
                      child: const SizedBox.expand(),
                    ),
                    Transform.scale(
                      scale: fill,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                    CustomPaint(
                      size: const Size.square(RbSize.iconSmall),
                      painter: DrawnCheckPainter(
                        progress: check,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              Stack(
                children: <Widget>[
                  Text(AppTexts.onboardingDemoDone, style: style),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: strike,
                        child: SizedBox(
                          height: 1.5,
                          child: ColoredBox(color: colors.primary),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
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
