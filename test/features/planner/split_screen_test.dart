import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/consent/data/ai_consent_repository.dart';
import 'package:relaxplan/features/consent/data/ai_consent_snapshot.dart';
import 'package:relaxplan/features/consent/state/ai_consent_controller.dart';
import 'package:relaxplan/features/planner/data/planner_repository.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/ui/split_screen.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

import '../../a11y/a11y_helpers.dart';

class _Consent implements AiConsentRepository {
  bool granted = true;
  int fetches = 0;

  @override
  Future<AiConsentSnapshot> fetch() async {
    fetches++;
    return AiConsentSnapshot(
      document: const AiConsentDocument(
        title: 'Judul consent uji',
        text: 'Isi consent uji.',
        version: 2,
      ),
      state: AiConsentState(
        granted: granted,
        acceptedVersion: granted ? 2 : 1,
        requiredVersion: 2,
      ),
    );
  }

  @override
  Future<AiConsentState> accept() async {
    granted = true;
    return const AiConsentState(
      granted: true,
      acceptedVersion: 2,
      requiredVersion: 2,
    );
  }
}

class _Planner implements PlannerRepository {
  Exception? error;

  /// Bila diisi, dipakai sebagai jawaban sukses.
  SplitResult? result;
  final List<SplitRequest> requests = <SplitRequest>[];

  @override
  Future<SplitLimits> fetchLimits() async => SplitLimits.fallback;

  @override
  Future<SplitResult> split(SplitRequest request) async {
    requests.add(request);
    final Exception? failure = error;
    if (failure != null) {
      throw failure;
    }
    final SplitResult? custom = result;
    if (custom != null) {
      return custom;
    }
    return const SplitResult(
      method: 'even_spread',
      aiText: true,
      items: <SplitItem>[
        SplitItem(
          date: '2026-12-06',
          portionPercent: 100,
          minutes: 60,
          title: 'Laporan: susun kerangka',
          description: 'Mulai dari daftar bagian.',
        ),
      ],
      skippedDates: <String>[],
      remainingToday: 9,
    );
  }
}

const SplitResult _threeDays = SplitResult(
  method: 'even_spread',
  aiText: true,
  items: <SplitItem>[
    SplitItem(
      date: '2026-12-06',
      portionPercent: 34,
      minutes: 60,
      title: 'Bagian pertama',
      description: '',
    ),
    SplitItem(
      date: '2026-12-07',
      portionPercent: 33,
      minutes: 60,
      title: 'Bagian kedua',
      description: '',
    ),
    SplitItem(
      date: '2026-12-08',
      portionPercent: 33,
      minutes: 60,
      title: 'Bagian ketiga',
      description: '',
    ),
  ],
  skippedDates: <String>[],
  remainingToday: 8,
);

const SplitPrefill _prefill = SplitPrefill(
  title: 'Laporan',
  deadline: '2026-12-08',
);

Future<void> _pump(
  WidgetTester tester,
  _Planner planner,
  _Consent consent, {
  bool tall = true,
}) async {
  if (tall) {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        plannerRepositoryProvider.overrideWithValue(planner),
        aiConsentRepositoryProvider.overrideWithValue(consent),
        categoriesProvider.overrideWith(
          (ref) => Stream.value(const <Category>[]),
        ),
        dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
      ],
      child: MaterialApp(
        theme: RbTheme.light(),
        locale: const Locale('id'),
        supportedLocales: const <Locale>[Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const SplitScreen(prefill: _prefill),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _fillAndSubmit(WidgetTester tester) async {
  await tester.enterText(
    find.descendant(
      of: find.byKey(const Key('split_minutes_field')),
      matching: find.byType(TextField),
    ),
    '60',
  );
  await tester.tap(find.byKey(const Key('split_submit')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('isian belum lengkap: galat tampil, tidak ada permintaan', (
    tester,
  ) async {
    final _Planner planner = _Planner();
    await _pump(tester, planner, _Consent());

    await tester.tap(find.byKey(const Key('split_submit')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.splitErrorMinutes), findsOneWidget);
    expect(find.text(AppTexts.splitCheckFields), findsOneWidget);
    expect(planner.requests, isEmpty);
  });

  testWidgets('kirim: membawa isian dan menampilkan usulan berlabel', (
    tester,
  ) async {
    final _Planner planner = _Planner();
    await _pump(tester, planner, _Consent());

    await tester.tap(find.byKey(const Key('split_skip_7')));
    await tester.pumpAndSettle();
    await _fillAndSubmit(tester);

    final SplitRequest sent = planner.requests.single;
    expect(sent.title, 'Laporan');
    expect(sent.startDate, '2026-12-06');
    expect(sent.deadline, '2026-12-08');
    expect(sent.skipWeekdays, <int>[7]);
    expect(find.text(AppTexts.splitAiLabel), findsOneWidget);
    expect(find.text('Laporan: susun kerangka'), findsOneWidget);
  });

  testWidgets('galat server: SCR-P17, isian tetap ada', (tester) async {
    final _Planner planner = _Planner()
      ..error = const ApiException(
        kind: ApiErrorKind.server,
        message: 'abaikan',
      );
    await _pump(tester, planner, _Consent());
    await _fillAndSubmit(tester);

    expect(find.text(AppTexts.splitFailedTitle), findsOneWidget);
    expect(find.text(AppTexts.splitFailedMessage), findsOneWidget);

    await tester.tap(find.byKey(const Key('split_edit')));
    await tester.pumpAndSettle();
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('jatah harian habis: tanpa "Coba lagi"', (tester) async {
    final _Planner planner = _Planner()
      ..error = const ApiException(
        kind: ApiErrorKind.rateLimited,
        code: 'daily_limit',
        message: 'Jatah hari ini habis.',
      );
    await _pump(tester, planner, _Consent());
    await _fillAndSubmit(tester);

    expect(find.text('Jatah hari ini habis.'), findsOneWidget);
    expect(find.byKey(const Key('split_retry')), findsNothing);
    expect(find.byKey(const Key('split_manual')), findsOneWidget);
  });

  testWidgets('422: pesan server tampil di kolomnya', (tester) async {
    final _Planner planner = _Planner()
      ..error = const ApiException(
        kind: ApiErrorKind.validation,
        message: 'Periksa isian.',
        fieldErrors: <String, List<String>>{
          'deadline': <String>['Tenggat dari server.'],
        },
      );
    await _pump(tester, planner, _Consent());
    await _fillAndSubmit(tester);

    expect(find.text('Tenggat dari server.'), findsOneWidget);
    expect(find.byKey(const Key('split_submit')), findsOneWidget);
  });

  testWidgets('403 consent_required: gerbang terbuka lagi, isian utuh', (
    tester,
  ) async {
    final _Consent consent = _Consent();
    final _Planner planner = _Planner()
      ..error = const ApiException(
        kind: ApiErrorKind.consentRequired,
        message: 'Setujui dulu.',
      );
    await _pump(tester, planner, consent);
    consent.granted = false;
    await _fillAndSubmit(tester);

    expect(find.text('Judul consent uji'), findsOneWidget);

    await tester.tap(find.byKey(const Key('consent_accept')));
    await tester.pumpAndSettle();
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
  });

  testWidgets('belum setuju: formulir tertahan gerbang', (tester) async {
    await _pump(tester, _Planner(), _Consent()..granted = false);

    expect(find.byKey(const Key('consent_accept')), findsOneWidget);
    expect(find.byKey(const Key('split_submit')), findsNothing);
  });

  testWidgets('pratinjau: ubah porsi, total ditandai, ratakan memulihkan', (
    tester,
  ) async {
    final _Planner planner = _Planner()..result = _threeDays;
    await _pump(tester, planner, _Consent());
    await _fillAndSubmit(tester);

    expect(find.text(AppTexts.splitTotalOk), findsOneWidget);

    await tester.tap(find.byKey(const Key('split_step_up_0')));
    await tester.pumpAndSettle();
    expect(find.text('39%'), findsOneWidget);
    expect(find.text(AppTexts.splitTotalOff(105, 5)), findsOneWidget);
    expect(find.text(AppTexts.splitTotalHint), findsOneWidget);

    await tester.tap(find.byKey(const Key('split_even')));
    await tester.pumpAndSettle();
    expect(find.text('34%'), findsOneWidget);
    expect(find.text(AppTexts.splitTotalOk), findsOneWidget);
    expect(find.text(AppTexts.splitTotalHint), findsNothing);
  });

  testWidgets('pratinjau: hapus hari, total turun, hari terakhir tetap', (
    tester,
  ) async {
    final _Planner planner = _Planner()..result = _threeDays;
    await _pump(tester, planner, _Consent());
    await _fillAndSubmit(tester);

    await tester.tap(find.byKey(const Key('split_remove_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('split_day_2')), findsNothing);
    expect(find.text(AppTexts.splitTotalOff(66, -34)), findsOneWidget);

    await tester.tap(find.byKey(const Key('split_remove_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('split_day_1')), findsNothing);
    expect(find.byKey(const Key('split_remove_0')), findsNothing);
    expect(find.byKey(const Key('split_move_0')), findsOneWidget);
  });

  testWidgets('aksesibilitas: teks 200%, tanpa overflow, target 48dp', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await _pump(tester, _Planner(), _Consent(), tall: false);

    await expectAccessibleTargets(tester);
  });
}
