import 'package:relaxplan/core/texts/app_texts.dart';

/// Jenis ilustrasi satu slide Onboarding; `OnboardingPanel` memetakannya ke
/// warna dan gambar (data di sini tidak mengenal tampilan).
enum OnboardingSlideKind { tasks, split, focus, rest }

/// Isi satu slide Onboarding (SCR-P02).
class OnboardingSlide {
  const OnboardingSlide({
    required this.kind,
    required this.title,
    required this.body,
  });

  final OnboardingSlideKind kind;
  final String title;
  final String body;
}

/// Urutan slide dari bank teks Design bagian 8. Slide fokus dan tidur
/// menggambarkan fitur Fase 2; apakah tetap tampil di rilis Fase 1
/// diputuskan lewat OQ-P28 (cukup ubah daftar ini).
const List<OnboardingSlide> onboardingSlides = <OnboardingSlide>[
  OnboardingSlide(
    kind: OnboardingSlideKind.tasks,
    title: AppTexts.onboardingTasksTitle,
    body: AppTexts.onboardingTasksBody,
  ),
  OnboardingSlide(
    kind: OnboardingSlideKind.split,
    title: AppTexts.onboardingSplitTitle,
    body: AppTexts.onboardingSplitBody,
  ),
  OnboardingSlide(
    kind: OnboardingSlideKind.focus,
    title: AppTexts.onboardingFocusTitle,
    body: AppTexts.onboardingFocusBody,
  ),
  OnboardingSlide(
    kind: OnboardingSlideKind.rest,
    title: AppTexts.onboardingRestTitle,
    body: AppTexts.onboardingRestBody,
  ),
];
