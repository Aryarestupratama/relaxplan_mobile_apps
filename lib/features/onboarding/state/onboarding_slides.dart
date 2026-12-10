import 'package:flutter/widgets.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';

/// Isi satu slide Onboarding (SCR-P02).
class OnboardingSlide {
  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// Urutan slide dari bank teks Design bagian 8. Slide fokus dan tidur
/// menggambarkan fitur Fase 2; apakah tetap tampil di rilis Fase 1
/// diputuskan lewat OQ-P28 (cukup ubah daftar ini).
const List<OnboardingSlide> onboardingSlides = <OnboardingSlide>[
  OnboardingSlide(
    icon: RbIcons.onboardingTasks,
    title: AppTexts.onboardingTasksTitle,
    body: AppTexts.onboardingTasksBody,
  ),
  OnboardingSlide(
    icon: RbIcons.onboardingSplit,
    title: AppTexts.onboardingSplitTitle,
    body: AppTexts.onboardingSplitBody,
  ),
  OnboardingSlide(
    icon: RbIcons.onboardingFocus,
    title: AppTexts.onboardingFocusTitle,
    body: AppTexts.onboardingFocusBody,
  ),
  OnboardingSlide(
    icon: RbIcons.onboardingRest,
    title: AppTexts.onboardingRestTitle,
    body: AppTexts.onboardingRestBody,
  ),
];
