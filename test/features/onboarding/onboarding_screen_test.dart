import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/onboarding/data/onboarding_preferences.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_providers.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_screen.dart';

import '../../a11y/a11y_helpers.dart';

class _FakeOnboardingPreferences implements OnboardingPreferences {
  bool done = false;

  @override
  bool get onboardingDone => done;

  @override
  Future<void> markOnboardingDone() async => done = true;
}

Widget _app(
  _FakeOnboardingPreferences prefs, {
  double textScale = 1,
  bool reduceMotion = false,
}) {
  final GoRouter router = GoRouter(
    initialLocation: '/welcome',
    routes: <RouteBase>[
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const Scaffold(body: Text('masuk')),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const Scaffold(body: Text('daftar')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [onboardingPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp.router(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

/// Slide terakhir punya loop bintang (P146) sehingga `pumpAndSettle` tidak
/// pernah selesai di sana; pindah slide dan masuknya diputar dengan `pump`.
Future<void> _toLastSlide(WidgetTester tester) async {
  for (int i = 1; i < onboardingSlides.length; i++) {
    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pump();
    await tester.pump(RbMotion.screen);
    await tester.pump(const Duration(seconds: 1));
  }
}

List<double> _starOpacities(WidgetTester tester) {
  return tester
      .widgetList<Opacity>(
        find.descendant(
          of: find.byKey(const Key('onboarding_stars')),
          matching: find.byType(Opacity),
        ),
      )
      .map((Opacity o) => o.opacity)
      .toList();
}

void main() {
  test('empat slide sesuai bank teks Design', () {
    expect(onboardingSlides, hasLength(4));
    expect(onboardingSlides.first.title, AppTexts.onboardingTasksTitle);
  });

  testWidgets('slide pertama, penanda langkah, dan Lanjut', (tester) async {
    final _FakeOnboardingPreferences prefs = _FakeOnboardingPreferences();
    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.onboardingTasksTitle), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 1 dari 4'), findsOneWidget);
    expect(find.text(AppTexts.onboardingSkip), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.onboardingSplitTitle), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 2 dari 4'), findsOneWidget);
    expect(prefs.done, isFalse);
  });

  testWidgets('nama aplikasi tampil di atas sebagai teks', (tester) async {
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.appName), findsOneWidget);
  });

  testWidgets('tiap slide punya panel lavender dengan ikon penanda', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();
    expect(find.byIcon(RbIcons.onboardingTasks), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(find.byIcon(RbIcons.onboardingSplit), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pumpAndSettle();
    expect(find.byIcon(RbIcons.focus), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pump();
    await tester.pump(RbMotion.screen);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byIcon(RbIcons.onboardingRest), findsOneWidget);
  });

  testWidgets('panel tanpa keterangan placeholder "[ilustrasi: ...]"', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();

    expect(find.textContaining('[ilustrasi', findRichText: true), findsNothing);
  });

  testWidgets('panel dekoratif: judul terbaca, ikon penanda tidak', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(AppTexts.onboardingTasksTitle),
      findsAtLeastNWidgets(1),
    );
    expect(
      find.ancestor(
        of: find.byIcon(RbIcons.onboardingTasks),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    handle.dispose();
  });

  testWidgets('geser berpindah slide', (tester) async {
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(const Key('onboarding_pages')),
      const Offset(-400, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.onboardingSplitTitle), findsOneWidget);
  });

  testWidgets('Lewati menandai selesai dan membuka Masuk', (tester) async {
    final _FakeOnboardingPreferences prefs = _FakeOnboardingPreferences();
    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await tester.pumpAndSettle();

    expect(prefs.done, isTrue);
    expect(find.text('masuk'), findsOneWidget);
  });

  testWidgets('slide terakhir: tanpa Lewati, Buat akun membuka Daftar', (
    tester,
  ) async {
    final _FakeOnboardingPreferences prefs = _FakeOnboardingPreferences();
    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();
    await _toLastSlide(tester);

    expect(find.text(AppTexts.onboardingRestTitle), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 4 dari 4'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
    expect(find.byKey(const Key('onboarding_next')), findsNothing);

    await tester.tap(find.byKey(const Key('onboarding_sign_up')));
    await tester.pumpAndSettle();

    expect(prefs.done, isTrue);
    expect(find.text('daftar'), findsOneWidget);
  });

  testWidgets('slide terakhir: Saya sudah punya akun membuka Masuk', (
    tester,
  ) async {
    final _FakeOnboardingPreferences prefs = _FakeOnboardingPreferences();
    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();
    await _toLastSlide(tester);

    await tester.tap(find.byKey(const Key('onboarding_sign_in')));
    await tester.pumpAndSettle();

    expect(prefs.done, isTrue);
    expect(find.text('masuk'), findsOneWidget);
  });

  testWidgets('pengurangan gerak: Lanjut berpindah tanpa animasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_FakeOnboardingPreferences(), reduceMotion: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding_next')));
    await tester.pump();

    expect(find.text(AppTexts.onboardingSplitTitle), findsOneWidget);
  });

  testWidgets('teks utuh pada skala 200%', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(_FakeOnboardingPreferences(), textScale: 2));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppTexts.onboardingTasksTitle), findsOneWidget);
  });

  testWidgets('bintang hanya di slide terakhir dan berkedip tanpa henti', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding_stars')), findsNothing);

    await _toLastSlide(tester);
    expect(find.byKey(const Key('onboarding_stars')), findsOneWidget);
    expect(find.byIcon(RbIcons.onboardingStar), findsNWidgets(3));
    expect(tester.hasRunningAnimations, isTrue);

    final List<double> before = _starOpacities(tester);
    await tester.pump(const Duration(milliseconds: 700));
    expect(_starOpacities(tester), isNot(equals(before)));
  });

  testWidgets('pengurangan gerak: bintang tampil diam dan loop mati', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(_FakeOnboardingPreferences(), reduceMotion: true),
    );
    await tester.pumpAndSettle();
    for (int i = 1; i < onboardingSlides.length; i++) {
      await tester.tap(find.byKey(const Key('onboarding_next')));
      await tester.pumpAndSettle();
    }

    expect(find.byIcon(RbIcons.onboardingStar), findsNWidgets(3));
    expect(tester.hasRunningAnimations, isFalse);
    expect(_starOpacities(tester), everyElement(1.0));
  });

  testWidgets('kembali dari slide terakhir menghentikan loop bintang', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_FakeOnboardingPreferences()));
    await tester.pumpAndSettle();
    await _toLastSlide(tester);

    await tester.fling(
      find.byKey(const Key('onboarding_pages')),
      const Offset(400, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.onboardingFocusTitle), findsOneWidget);
    expect(find.byKey(const Key('onboarding_stars')), findsNothing);
  });

  testWidgets(
    'aksesibilitas: target 48dp dan berlabel di slide pertama dan terakhir',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(_app(_FakeOnboardingPreferences(), textScale: 2));
      await tester.pumpAndSettle();
      await expectAccessibleTargets(tester);

      await _toLastSlide(tester);
      await expectAccessibleTargets(tester);
    },
  );
}
