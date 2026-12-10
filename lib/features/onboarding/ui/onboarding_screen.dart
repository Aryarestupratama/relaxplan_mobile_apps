import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_providers.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';
import 'package:relaxplan/shared/widgets/page_indicator.dart';

/// Onboarding (SCR-P02): slide pengenalan untuk tamu, sekali per perangkat.
/// "Lewati" menuju Masuk; slide terakhir menawarkan Daftar atau Masuk
/// (Design bagian 6). Penyiapan pengingat (SCR-P07) baru muncul setelah
/// akun ada. Layar ini sepenuhnya lokal: tanpa status memuat, galat, atau
/// offline.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  bool _finishing = false;

  bool get _isLast => _page == onboardingSlides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final int target = _page + 1;
    final Duration duration = RbMotion.resolve(context, RbMotion.screen);
    if (duration == Duration.zero) {
      _controller.jumpToPage(target);
      return;
    }
    await _controller.animateToPage(
      target,
      duration: duration,
      curve: RbMotion.curve,
    );
  }

  /// Menandai Onboarding selesai lalu membuka [route]. Router diambil lebih
  /// dulu karena menandai selesai memicu pengalihan yang menutup layar ini.
  Future<void> _finish(String route) async {
    if (_finishing) {
      return;
    }
    setState(() => _finishing = true);
    final GoRouter router = GoRouter.of(context);
    await ref.read(onboardingPendingProvider.notifier).complete();
    router.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(
                space.guestPadding,
                space.sm,
                space.sm,
                0,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        AppTexts.appName,
                        style: text.h3.copyWith(color: colors.primary),
                      ),
                    ),
                    if (!_isLast)
                      TextButton(
                        key: const Key('onboarding_skip'),
                        onPressed: _finishing
                            ? null
                            : () => _finish(AppRoutes.signIn),
                        child: const Text(AppTexts.onboardingSkip),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                key: const Key('onboarding_pages'),
                controller: _controller,
                itemCount: onboardingSlides.length,
                onPageChanged: (int page) => setState(() => _page = page),
                itemBuilder: (context, int index) =>
                    _SlideView(slide: onboardingSlides[index]),
              ),
            ),
            SizedBox(height: space.lg),
            Center(
              child: PageIndicator(
                count: onboardingSlides.length,
                index: _page,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(space.guestPadding),
              child: _isLast
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        FilledButton(
                          key: const Key('onboarding_sign_up'),
                          onPressed: _finishing
                              ? null
                              : () => _finish(AppRoutes.signUp),
                          child: const Text(AppTexts.onboardingCreateAccount),
                        ),
                        SizedBox(height: space.sm),
                        TextButton(
                          key: const Key('onboarding_sign_in'),
                          onPressed: _finishing
                              ? null
                              : () => _finish(AppRoutes.signIn),
                          child: const Text(AppTexts.onboardingHaveAccount),
                        ),
                      ],
                    )
                  : FilledButton(
                      key: const Key('onboarding_next'),
                      onPressed: _next,
                      child: const Text(AppTexts.onboardingNext),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    // Dapat digulir agar teks tetap utuh pada skala 200% (RULE-P055).
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: space.guestPadding,
        vertical: space.xl,
      ),
      child: Column(
        children: <Widget>[
          // Ilustrasi sementara: wadah pastel dengan ikon (Design bagian
          // 10); dekoratif, jadi disembunyikan dari pembaca layar.
          ExcludeSemantics(
            child: Container(
              width: RbSize.onboardingIllustration,
              height: RbSize.onboardingIllustration,
              decoration: BoxDecoration(
                color: colors.softLavender,
                shape: BoxShape.circle,
              ),
              child: Icon(
                slide.icon,
                size: RbSize.illustration,
                color: colors.primary,
              ),
            ),
          ),
          SizedBox(height: space.xxl),
          Semantics(
            header: true,
            child: Text(
              slide.title,
              style: text.h1,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: space.md),
          Text(slide.body, style: text.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
