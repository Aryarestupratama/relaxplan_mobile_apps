import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_reveal.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ilustrasi slide 2 (mockup O2): contoh "Saran AI" berisi porsi lima hari
/// dan tombol Terapkan (hanya gambar, bukan kontrol).
///
/// Adegan satu kali (bukan loop) mengikuti [progress]: kartu mendarat, lima
/// porsi hari muncul bergantian dengan angka naik dari 0%, dua langkah
/// bergeser masuk, lalu tombol Terapkan muncul dan berdenyut sekali. Tanpa
/// [progress], gambar tampil utuh.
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

    return OnboardingReveal(
      progress: progress,
      begin: 0,
      end: 0.28,
      dy: 18,
      scaleFrom: 0.9,
      curve: RbMotion.land,
      child: SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: OnboardingReveal(
                progress: progress,
                begin: 0.12,
                end: 0.34,
                dy: 6,
                child: AppChip(
                  label: AppTexts.splitAiLabel,
                  icon: RbIcons.ai,
                  background: colors.softLavender,
                ),
              ),
            ),
            SizedBox(height: space.sm),
            OnboardingReveal(
              progress: progress,
              begin: 0.18,
              end: 0.40,
              dy: 6,
              child: Text(
                AppTexts.onboardingDemoPlanTitle,
                style: text.small.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: space.sm),
            Row(
              children: <Widget>[
                for (int i = 0; i < 5; i++) ...<Widget>[
                  if (i > 0) SizedBox(width: space.xs),
                  Expanded(
                    child: _DayCell(
                      label: SplitLabels.shortDays[i],
                      progress: progress,
                      begin: 0.30 + i * 0.07,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: space.sm),
            OnboardingReveal(
              progress: progress,
              begin: 0.66,
              end: 0.82,
              dx: -12,
              dy: 0,
              child: Text(AppTexts.onboardingDemoStep1, style: text.caption),
            ),
            OnboardingReveal(
              progress: progress,
              begin: 0.72,
              end: 0.88,
              dx: -12,
              dy: 0,
              child: Text(AppTexts.onboardingDemoStep2, style: text.caption),
            ),
            SizedBox(height: space.sm),
            Align(
              alignment: Alignment.centerRight,
              child: OnboardingReveal(
                progress: progress,
                begin: 0.80,
                end: 0.94,
                dy: 8,
                child: _ApplyButton(progress: progress),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol Terapkan (gambar): berdenyut sekali setelah muncul.
class _ApplyButton extends StatelessWidget {
  const _ApplyButton({required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return AnimatedBuilder(
      animation: progress,
      builder: (BuildContext context, Widget? child) {
        final double pulse = onboardingSpan(progress.value, 0.92, 1);
        // 0 -> 1 -> 0 dalam satu denyut, puncak 6%.
        final double scale = 1 + 0.06 * (1 - (2 * pulse - 1).abs());
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.sm),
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
    );
  }
}

/// Satu porsi hari: muncul pada [begin], angkanya naik dari 0 ke nilai
/// bank teks.
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.progress,
    required this.begin,
  });

  final String label;
  final Animation<double> progress;
  final double begin;

  static int get _target =>
      int.tryParse(AppTexts.onboardingDemoPercent.replaceAll('%', '')) ?? 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return OnboardingReveal(
      progress: progress,
      begin: begin,
      end: begin + 0.18,
      dy: 8,
      scaleFrom: 0.85,
      curve: RbMotion.land,
      child: Container(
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
            AnimatedBuilder(
              animation: progress,
              builder: (BuildContext context, Widget? _) {
                final double p = onboardingSpan(
                  progress.value,
                  begin + 0.04,
                  begin + 0.26,
                  RbMotion.appear,
                );
                final String value = p >= 1
                    ? AppTexts.onboardingDemoPercent
                    : '${(_target * p).round()}%';
                return Text(value, style: text.caption);
              },
            ),
          ],
        ),
      ),
    );
  }
}
