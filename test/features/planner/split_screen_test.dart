import 'dart:async';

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
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/plan_repository.dart';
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

  /// Bila diisi, jawaban baru datang setelah [Completer] selesai (untuk
  /// menahan layar memuat).
  Completer<SplitResult>? gate;
  final List<SplitRequest> requests = <SplitRequest>[];

  @override
  Future<SplitLimits> fetchLimits() async => SplitLimits.fallback;

  @override
  Future<SplitResult> split(SplitRequest request) async {
    requests.add(request);
    final Completer<SplitResult>? pending = gate;
    if (pending != null) {
      return pending.future;
    }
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

class _Plans implements PlanRepository {
  _Plans(this.clock);

  final DateTime Function() clock;
  final List<PlanDraft> applied = <PlanDraft>[];
  int undos = 0;
  Exception? applyError;
  PlanUndoResult undoResult = PlanUndoResult.undone;

  @override
  Future<AppliedPlan> apply(PlanDraft draft) async {
    final Exception? failure = applyError;
    if (failure != null) {
      throw failure;
    }
    applied.add(draft);
    return AppliedPlan(
      planId: 'plan-1',
      taskIds: <String>[for (int i = 0; i < draft.parts.length; i++) 't$i'],
      appliedAt: clock(),
    );
  }

  @override
  Future<PlanUndoResult> undo(String planId) async {
    undos++;
    return undoResult;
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
  _Plans? plans,
  DateTime Function()? clock,
}) async {
  final DateTime Function() now = clock ?? () => DateTime(2026, 12, 6, 10);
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
        clockProvider.overrideWithValue(now),
        if (plans != null) planRepositoryProvider.overrideWithValue(plans),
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

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('split_title_field')),
        matching: find.byType(TextField),
      ),
      '',
    );
    await tester.tap(find.byKey(const Key('split_submit')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.errorTitleRequired), findsOneWidget);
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
    expect(find.byKey(const Key('split_minutes_value')), findsOneWidget);
    expect(find.text('1 jam'), findsOneWidget);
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
    expect(find.byKey(const Key('split_minutes_value')), findsOneWidget);
    expect(find.text('1 jam'), findsOneWidget);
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

  group('Terapkan dan Batalkan', () {
    testWidgets('Terapkan hanya aktif bila total 100%', (tester) async {
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(tester, planner, _Consent(), plans: _Plans(DateTime.now));
      await _fillAndSubmit(tester);

      expect(find.text(AppTexts.splitQuotaLeft(8)), findsOneWidget);
      FilledButton apply() =>
          tester.widget<FilledButton>(find.byKey(const Key('split_apply')));
      expect(apply().onPressed, isNotNull);

      await tester.tap(find.byKey(const Key('split_step_up_0')));
      await tester.pumpAndSettle();
      expect(apply().onPressed, isNull);

      await tester.tap(find.byKey(const Key('split_even')));
      await tester.pumpAndSettle();
      expect(apply().onPressed, isNotNull);
    });

    testWidgets('Terapkan membuat rencana lalu tampil sukses dengan Batalkan', (
      tester,
    ) async {
      final DateTime start = DateTime(2026, 12, 6, 10);
      final _Plans plans = _Plans(() => start);
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: plans,
        clock: () => start,
      );
      await _fillAndSubmit(tester);

      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();

      expect(plans.applied.single.parts, hasLength(3));
      expect(plans.applied.single.title, 'Laporan');
      expect(find.text(AppTexts.splitAppliedTitle), findsOneWidget);
      expect(find.text(AppTexts.splitAppliedMessage(3)), findsOneWidget);
      expect(find.text(AppTexts.splitQuotaLeft(8)), findsOneWidget);
      expect(find.text(AppTexts.splitUndoLabel(10)), findsOneWidget);
      expect(find.byKey(const Key('split_apply')), findsNothing);
    });

    testWidgets('Batalkan kembali ke pratinjau dengan suntingan utuh', (
      tester,
    ) async {
      final DateTime start = DateTime(2026, 12, 6, 10);
      final _Plans plans = _Plans(() => start);
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: plans,
        clock: () => start,
      );
      await _fillAndSubmit(tester);
      await tester.tap(find.byKey(const Key('split_remove_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('split_even')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();
      expect(find.text(AppTexts.splitAppliedMessage(2)), findsOneWidget);

      await tester.tap(find.byKey(const Key('split_undo')));
      await tester.pumpAndSettle();

      expect(plans.undos, 1);
      expect(find.text(AppTexts.splitUndone), findsOneWidget);
      expect(find.byKey(const Key('split_apply')), findsOneWidget);
      expect(find.byKey(const Key('split_day_2')), findsNothing);
    });

    testWidgets('Batalkan hilang setelah 10 detik', (tester) async {
      DateTime now = DateTime(2026, 12, 6, 10);
      final DateTime start = now;
      final _Plans plans = _Plans(() => start);
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(tester, planner, _Consent(), plans: plans, clock: () => now);
      await _fillAndSubmit(tester);
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('split_undo')), findsOneWidget);

      now = start.add(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(AppTexts.splitUndoLabel(6)), findsOneWidget);

      now = start.add(const Duration(seconds: 11));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('split_undo')), findsNothing);
      expect(find.byKey(const Key('split_see_tasks')), findsOneWidget);
    });

    testWidgets('Batalkan ditolak: pesan tampil dan tombol hilang', (
      tester,
    ) async {
      final DateTime start = DateTime(2026, 12, 6, 10);
      final _Plans plans = _Plans(() => start)
        ..undoResult = PlanUndoResult.blocked;
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: plans,
        clock: () => start,
      );
      await _fillAndSubmit(tester);
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('split_undo')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.splitUndoBlocked), findsOneWidget);
      expect(find.byKey(const Key('split_undo')), findsNothing);
      expect(find.text(AppTexts.splitAppliedTitle), findsOneWidget);
    });

    testWidgets('Terapkan gagal: pesan di pratinjau, pilihan utuh', (
      tester,
    ) async {
      final _Plans plans = _Plans(DateTime.now)
        ..applyError = Exception('gagal');
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(tester, planner, _Consent(), plans: plans);
      await _fillAndSubmit(tester);

      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.splitApplyFailed), findsOneWidget);
      expect(find.byKey(const Key('split_apply')), findsOneWidget);
      expect(find.byKey(const Key('split_day_2')), findsOneWidget);
    });

    testWidgets('sukses: teks 200%, tanpa overflow, target 48dp', (
      tester,
    ) async {
      useNarrowScreenWithLargeText(tester);
      final DateTime start = DateTime(2026, 12, 6, 10);
      final _Plans plans = _Plans(() => start);
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        tall: false,
        plans: plans,
        clock: () => start,
      );
      await tester.ensureVisible(find.byKey(const Key('split_submit')));
      await tester.tap(find.byKey(const Key('split_submit')));
      await tester.pumpAndSettle();
      // ListView membangun item secara malas: gulir sampai tombol ada.
      await tester.scrollUntilVisible(
        find.byKey(const Key('split_apply')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();
      expect(find.text(AppTexts.splitAppliedTitle), findsOneWidget);

      await expectAccessibleTargets(tester);
    });
  });

  group('429 ramah', () {
    testWidgets('busy: Coba lagi menunggu Retry-After lalu aktif', (
      tester,
    ) async {
      DateTime now = DateTime(2026, 12, 6, 10);
      final DateTime start = now;
      final _Planner planner = _Planner()
        ..error = const ApiException(
          kind: ApiErrorKind.rateLimited,
          code: 'busy',
          message: 'Terlalu sering.',
          retryAfter: Duration(seconds: 30),
        );
      await _pump(tester, planner, _Consent(), clock: () => now);
      await _fillAndSubmit(tester);

      FilledButton retry() =>
          tester.widget<FilledButton>(find.byKey(const Key('split_retry')));
      expect(find.text('Terlalu sering.'), findsOneWidget);
      expect(find.text(AppTexts.splitRetryIn(30)), findsOneWidget);
      expect(retry().onPressed, isNull);

      now = start.add(const Duration(seconds: 31));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(AppTexts.retry), findsOneWidget);
      expect(retry().onPressed, isNotNull);
      expect(planner.requests, hasLength(1));
    });

    testWidgets('daily_limit: jatah kembali dalam hitungan jam', (
      tester,
    ) async {
      final _Planner planner = _Planner()
        ..error = const ApiException(
          kind: ApiErrorKind.rateLimited,
          code: 'daily_limit',
          message: 'Jatah habis.',
          retryAfter: Duration(hours: 5, minutes: 20),
        );
      await _pump(tester, planner, _Consent());
      await _fillAndSubmit(tester);

      expect(find.text(AppTexts.splitDailyBack('5 jam')), findsOneWidget);
      expect(find.byKey(const Key('split_retry')), findsNothing);
    });
  });

  group('selaras mockup 9', () {
    testWidgets('kepala: judul, "Langkah 1 dari 3", tiga segmen', (
      tester,
    ) async {
      await _pump(tester, _Planner(), _Consent());

      expect(find.text(AppTexts.splitTitle), findsOneWidget);
      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
      for (int i = 1; i <= 3; i++) {
        expect(find.byKey(Key('step_segment_$i')), findsOneWidget);
      }
      expect(find.byKey(const Key('split_back')), findsOneWidget);
    });

    testWidgets('langkah naik ke 2 di pratinjau dan 3 setelah Terapkan', (
      tester,
    ) async {
      final DateTime start = DateTime(2026, 12, 6, 10);
      final _Plans plans = _Plans(() => start);
      final _Planner planner = _Planner()..result = _threeDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: plans,
        clock: () => start,
      );
      await _fillAndSubmit(tester);
      expect(find.text('Langkah 2 dari 3'), findsOneWidget);

      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();
      expect(find.text('Langkah 3 dari 3'), findsOneWidget);
    });

    testWidgets(
      'pil tanggal singkat dan sebaris: "Min, 6 Des" dan "Sel, 8 Des"',
      (tester) async {
        await _pump(tester, _Planner(), _Consent());

        expect(
          find.descendant(
            of: find.byKey(const Key('split_start_pill')),
            matching: find.text('Min, 6 Des'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('split_deadline_pill')),
            matching: find.text('Sel, 8 Des'),
          ),
          findsOneWidget,
        );
        expect(find.text(AppTexts.splitStartLabel), findsOneWidget);
        expect(find.text(AppTexts.splitDeadlineLabel), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(const Key('split_start_pill'))).dy,
          tester.getTopLeft(find.byKey(const Key('split_deadline_pill'))).dy,
        );
      },
    );

    testWidgets(
      'stepper: bawaan 1 jam, tambah dua kali (30 mnt) lalu terkirim',
      (tester) async {
        final _Planner planner = _Planner();
        await _pump(tester, planner, _Consent());
        expect(find.text('1 jam'), findsOneWidget);

        await tester.tap(find.byKey(const Key('split_minutes_increase')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('split_minutes_increase')));
        await tester.pumpAndSettle();
        expect(find.text('1 jam 30 mnt'), findsOneWidget);

        await _fillAndSubmit(tester);
        expect(planner.requests.single.minutesPerDay, 90);
      },
    );

    testWidgets('lingkaran hari: ketuk memilih dan membatalkan', (
      tester,
    ) async {
      final _Planner planner = _Planner();
      await _pump(tester, planner, _Consent());

      await tester.tap(find.byKey(const Key('split_skip_6')));
      await tester.tap(find.byKey(const Key('split_skip_7')));
      await tester.tap(find.byKey(const Key('split_skip_6')));
      await tester.pumpAndSettle();
      await _fillAndSubmit(tester);

      expect(planner.requests.single.skipWeekdays, <int>[7]);
    });

    testWidgets('teks sesuai mockup: label, keterangan, tombol', (
      tester,
    ) async {
      await _pump(tester, _Planner(), _Consent());

      expect(find.text(AppTexts.splitIntro), findsOneWidget);
      expect(find.text('Waktu per hari'), findsOneWidget);
      expect(find.text(AppTexts.splitMinutesHint), findsOneWidget);
      expect(find.text(AppTexts.splitSkipHint), findsOneWidget);
      expect(find.text('Catatan (opsional)'), findsOneWidget);
      expect(find.text(AppTexts.splitSubmit), findsOneWidget);
    });
  });

  group('selaras mockup 10 (memuat)', () {
    Future<void> submitAndWait(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('split_submit')));
      await tester.pump();
    }

    testWidgets('panel, judul, keterangan, tiga kerangka, dan Batal', (
      tester,
    ) async {
      final _Planner planner = _Planner()..gate = Completer<SplitResult>();
      await _pump(tester, planner, _Consent());
      await submitAndWait(tester);

      expect(find.text(AppTexts.splitLoadingTitle), findsOneWidget);
      expect(find.text(AppTexts.splitLoadingMessage), findsOneWidget);
      for (int i = 1; i <= 3; i++) {
        expect(find.byKey(Key('split_skeleton_$i')), findsOneWidget);
      }
      expect(find.byKey(const Key('split_skeleton_4')), findsNothing);
      expect(find.byKey(const Key('split_loading_cancel')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('split_loading_cancel')),
          matching: find.text('Batal'),
        ),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
      expect(find.byKey(const Key('split_submit')), findsNothing);
    });

    testWidgets('Batal kembali ke formulir; jawaban yang terlambat dibuang', (
      tester,
    ) async {
      final Completer<SplitResult> gate = Completer<SplitResult>();
      final _Planner planner = _Planner()..gate = gate;
      await _pump(tester, planner, _Consent());

      await tester.tap(find.byKey(const Key('split_skip_7')));
      await tester.pumpAndSettle();
      await submitAndWait(tester);
      await tester.tap(find.byKey(const Key('split_loading_cancel')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.splitLoadingTitle), findsNothing);
      expect(find.byKey(const Key('split_submit')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('split_title_field')),
          matching: find.text('Laporan'),
        ),
        findsOneWidget,
      );

      // Jawaban permintaan pertama tiba setelah Batal: tidak tampil.
      gate.complete(_threeDays);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('split_submit')), findsOneWidget);
      expect(find.text('Bagian pertama'), findsNothing);
      expect(find.text(AppTexts.splitAiLabel), findsNothing);

      // Kirim lagi: isian utuh (hari dilewati ikut terkirim) dan hanya
      // jawaban permintaan kedua yang tampil.
      planner.gate = null;
      await _fillAndSubmit(tester);
      expect(planner.requests, hasLength(2));
      expect(planner.requests.last.title, 'Laporan');
      expect(planner.requests.last.skipWeekdays, <int>[7]);
      expect(find.text('Laporan: susun kerangka'), findsOneWidget);
      expect(find.text('Bagian pertama'), findsNothing);
    });

    testWidgets('galat yang tiba setelah Batal tidak memunculkan SCR-P17', (
      tester,
    ) async {
      final Completer<SplitResult> gate = Completer<SplitResult>();
      final _Planner planner = _Planner()..gate = gate;
      await _pump(tester, planner, _Consent());

      await submitAndWait(tester);
      await tester.tap(find.byKey(const Key('split_loading_cancel')));
      await tester.pumpAndSettle();

      gate.completeError(
        const ApiException(kind: ApiErrorKind.server, message: 'abaikan'),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.splitFailedTitle), findsNothing);
      expect(find.text('abaikan'), findsNothing);
      expect(find.byKey(const Key('split_submit')), findsOneWidget);
    });

    testWidgets('aksesibilitas memuat: teks 200%, tanpa overflow, 48dp', (
      tester,
    ) async {
      useNarrowScreenWithLargeText(tester);
      final _Planner planner = _Planner()..gate = Completer<SplitResult>();
      await _pump(tester, planner, _Consent(), tall: false);
      await submitAndWait(tester);

      expect(find.byKey(const Key('split_loading_cancel')), findsOneWidget);
      await expectAccessibleTargets(tester);
    });
  });

  testWidgets('aksesibilitas: teks 200%, tanpa overflow, target 48dp', (
    tester,
  ) async {
    useNarrowScreenWithLargeText(tester);
    await _pump(tester, _Planner(), _Consent(), tall: false);

    await expectAccessibleTargets(tester);
  });
}
