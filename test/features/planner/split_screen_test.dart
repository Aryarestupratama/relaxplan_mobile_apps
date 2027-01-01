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
import 'package:relaxplan/features/planner/data/study_period.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/ui/split_screen.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../../a11y/a11y_helpers.dart';
import '../tasks/task_fixtures.dart';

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

/// Teks keterangan sisa waktu batal di layar sukses.
String _undoHint() {
  final Text hint =
      find.byKey(const Key('split_undo_hint')).evaluate().single.widget as Text;
  return hint.data ?? '';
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
      parts: <AppliedPart>[
        for (final PlanPartDraft part in draft.parts)
          AppliedPart(
            date: part.date,
            title: part.title,
            startTime: part.startTime,
            endTime: part.endTime,
          ),
      ],
    );
  }

  @override
  Future<PlanUndoResult> undo(String planId) async {
    undos++;
    return undoResult;
  }

  @override
  Stream<String?> watchTitle(String id) => Stream<String?>.value(null);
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

/// Contoh dari mockup 11: lima hari, satu hari istirahat (Minggu 6 Des).
const SplitResult _mockupFiveDays = SplitResult(
  method: 'even_spread',
  aiText: true,
  items: <SplitItem>[
    SplitItem(
      date: '2026-12-03',
      portionPercent: 20,
      minutes: 120,
      title: 'Kerangka & kumpulkan data',
      description: 'Siapkan kerangka dan data praktikum.',
    ),
    SplitItem(
      date: '2026-12-04',
      portionPercent: 20,
      minutes: 120,
      title: 'Olah data praktikum',
      description: '',
    ),
    SplitItem(
      date: '2026-12-05',
      portionPercent: 25,
      minutes: 150,
      title: 'Tulis pendahuluan & metode',
      description: '',
    ),
    SplitItem(
      date: '2026-12-07',
      portionPercent: 20,
      minutes: 120,
      title: 'Tulis hasil & pembahasan',
      description: '',
    ),
    SplitItem(
      date: '2026-12-08',
      portionPercent: 15,
      minutes: 90,
      title: 'Revisi akhir & kumpulkan',
      description: '',
    ),
  ],
  skippedDates: <String>['2026-12-06'],
  remainingToday: 7,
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
  List<Task> tasks = const <Task>[],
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
        tasksProvider.overrideWith((ref) => Stream.value(tasks)),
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

/// Menutup lembar ubah hari bila terbuka.
Future<void> _close(WidgetTester tester) async {
  final Finder close = find.byKey(const Key('split_sheet_close'));
  if (close.evaluate().isNotEmpty) {
    await tester.ensureVisible(close);
    await tester.tap(close);
    await tester.pumpAndSettle();
  }
}

/// Membuka lembar hari ke-[index] di pratinjau (tombol ubah).
Future<void> _open(WidgetTester tester, int index) async {
  await _close(tester);
  await tester.tap(find.byKey(Key('split_edit_$index')));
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

  testWidgets('jam belajar: bawaan Pagi, ganti ke Malam, atau dilepas', (
    tester,
  ) async {
    final _Planner planner = _Planner();
    await _pump(tester, planner, _Consent());

    await _fillAndSubmit(tester);
    expect(planner.requests.last.preferredPeriod, StudyPeriod.morning);

    await tester.tap(find.byKey(const Key('split_edit')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('split_advanced_toggle')));
    await tester.tap(find.byKey(const Key('split_advanced_toggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('split_period_evening')));
    await tester.tap(find.byKey(const Key('split_period_evening')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('split_submit')));
    await tester.pumpAndSettle();
    expect(planner.requests.last.preferredPeriod, StudyPeriod.evening);

    await tester.tap(find.byKey(const Key('split_edit')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('split_advanced_toggle')));
    await tester.tap(find.byKey(const Key('split_advanced_toggle')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('split_period_evening')));
    await tester.tap(find.byKey(const Key('split_period_evening')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('split_submit')));
    await tester.pumpAndSettle();
    expect(planner.requests.last.preferredPeriod, isNull);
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

    expect(find.text(AppTexts.splitTotalOk), findsNothing);

    await _open(tester, 0);
    await tester.tap(find.byKey(const Key('split_step_up_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('split_portion_0')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('split_portion_0'))).data,
      '39%',
    );
    expect(find.text(AppTexts.splitTotalOff(105, 5)), findsOneWidget);
    expect(find.text(AppTexts.splitTotalHint), findsOneWidget);

    await _close(tester);
    await tester.tap(find.byKey(const Key('split_even')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('split_percent_0'))).data,
      '34%',
    );
    expect(find.text(AppTexts.splitTotalOk), findsNothing);
    expect(find.text(AppTexts.splitTotalHint), findsNothing);
  });

  testWidgets('pratinjau: hapus hari, total turun, hari terakhir tetap', (
    tester,
  ) async {
    final _Planner planner = _Planner()..result = _threeDays;
    await _pump(tester, planner, _Consent());
    await _fillAndSubmit(tester);

    await _open(tester, 0);
    await tester.tap(find.byKey(const Key('split_remove_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('split_day_2')), findsNothing);
    expect(find.text(AppTexts.splitTotalOff(66, -34)), findsOneWidget);

    // Hari yang terbuka dihapus: kartu tertutup lagi.
    await _open(tester, 0);
    await tester.tap(find.byKey(const Key('split_remove_0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('split_day_1')), findsNothing);
    await _open(tester, 0);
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

      await _open(tester, 0);
      await tester.tap(find.byKey(const Key('split_step_up_0')));
      await tester.pumpAndSettle();
      expect(apply().onPressed, isNull);

      await _close(tester);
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
      expect(find.byKey(const Key('split_undo')), findsOneWidget);
      expect(_undoHint(), contains(AppTexts.splitUndoHintCountdown(10)));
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
      await _open(tester, 0);
      await tester.tap(find.byKey(const Key('split_remove_0')));
      await tester.pumpAndSettle();
      await _close(tester);
      await tester.tap(find.byKey(const Key('split_even')));
      await tester.pumpAndSettle();
      await _close(tester);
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
      expect(_undoHint(), contains(AppTexts.splitUndoHintCountdown(6)));

      now = start.add(const Duration(seconds: 11));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('split_undo')), findsNothing);
      expect(find.byKey(const Key('split_undo_hint')), findsNothing);
      expect(find.byKey(const Key('split_see_schedule')), findsOneWidget);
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

  group('selaras mockup 12 (sukses)', () {
    final DateTime start = DateTime(2026, 12, 6, 10);

    Future<void> applied(
      WidgetTester tester, {
      SplitResult? result,
      DateTime Function()? clock,
    }) async {
      final _Planner planner = _Planner()..result = result ?? _mockupFiveDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: _Plans(() => start),
        clock: clock ?? () => start,
      );
      await _fillAndSubmit(tester);
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();
    }

    testWidgets('kepala: langkah 3 dari 3, tanpa judul dan tombol kembali', (
      tester,
    ) async {
      await applied(tester);

      expect(find.text(AppTexts.splitTitle), findsNothing);
      expect(find.byKey(const Key('split_back')), findsNothing);
      expect(find.text('Langkah 3 dari 3'), findsOneWidget);
      expect(find.byKey(const Key('split_success_mark')), findsOneWidget);
    });

    testWidgets('judul dan keterangan memakai teks mockup', (tester) async {
      await applied(tester);

      expect(find.text('Jadwal berhasil ditambahkan'), findsOneWidget);
      expect(
        find.text('5 bagian tugas sudah masuk ke daftar dan jadwalmu.'),
        findsOneWidget,
      );
    });

    testWidgets('daftar ringkasan: dua baris pertama dan "+3 lainnya"', (
      tester,
    ) async {
      await applied(tester);

      expect(find.text('Kerangka & kumpulkan data'), findsOneWidget);
      expect(find.text('Olah data praktikum'), findsOneWidget);
      expect(find.text('Kam, 3 Des'), findsOneWidget);
      expect(find.text('Jum, 4 Des'), findsOneWidget);
      expect(find.byKey(const Key('split_applied_item_2')), findsNothing);
      expect(find.text('+3 lainnya'), findsOneWidget);
    });

    testWidgets('tiga bagian atau kurang ditampilkan semua tanpa "lainnya"', (
      tester,
    ) async {
      await applied(tester, result: _threeDays);

      expect(find.byKey(const Key('split_applied_item_0')), findsOneWidget);
      expect(find.byKey(const Key('split_applied_item_1')), findsOneWidget);
      expect(find.byKey(const Key('split_applied_item_2')), findsOneWidget);
      expect(find.byKey(const Key('split_applied_more')), findsNothing);
    });

    testWidgets('tombol Lihat jadwal, Kembali ke Beranda, Batalkan, dan hint', (
      tester,
    ) async {
      await applied(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('split_see_schedule')),
          matching: find.text('Lihat jadwal'),
        ),
        findsOneWidget,
      );
      expect(find.text('Kembali ke Beranda'), findsOneWidget);
      expect(find.text('Batalkan'), findsOneWidget);
      expect(_undoHint(), 'Bisa dibatalkan dalam 10 detik');
      expect(find.text('Lihat tugas'), findsNothing);
    });

    testWidgets('sisa jatah tetap tampil walau tidak di mockup', (
      tester,
    ) async {
      await applied(tester);

      expect(find.byKey(const Key('split_applied_quota')), findsOneWidget);
      expect(find.text(AppTexts.splitQuotaLeft(7)), findsOneWidget);
    });

    testWidgets('setelah 10 detik Batalkan dan hint hilang, tombol tetap', (
      tester,
    ) async {
      DateTime now = start;
      await applied(tester, clock: () => now);

      now = start.add(const Duration(seconds: 11));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(const Key('split_undo')), findsNothing);
      expect(find.byKey(const Key('split_undo_hint')), findsNothing);
      expect(find.byKey(const Key('split_see_schedule')), findsOneWidget);
      expect(find.byKey(const Key('split_home')), findsOneWidget);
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
      'baris tanggal singkat berurutan: "Min, 6 Des" dan "Sel, 8 Des"',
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
          lessThan(
            tester.getTopLeft(find.byKey(const Key('split_deadline_pill'))).dy,
          ),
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
        expect(find.text('1,5 jam'), findsOneWidget);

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

    testWidgets('teks sesuai mockup 13: judul, keterangan, label, tombol', (
      tester,
    ) async {
      await _pump(tester, _Planner(), _Consent());

      expect(find.text(AppTexts.splitIntro), findsOneWidget);
      expect(find.byKey(const Key('split_subtitle')), findsOneWidget);
      expect(find.text('Waktu per hari'), findsOneWidget);
      // Catatan ada di dalam Opsi lanjutan.
      final Finder advanced = find.byKey(const Key('split_advanced_toggle'));
      await tester.ensureVisible(advanced);
      await tester.tap(advanced);
      await tester.pumpAndSettle();
      expect(find.text('Catatan (opsional)'), findsOneWidget);
      expect(find.text(AppTexts.splitNoteHint), findsOneWidget);
      expect(find.text(AppTexts.splitSubmit), findsOneWidget);
    });

    testWidgets('judul di bawah bar langkah, bukan di baris atas', (
      tester,
    ) async {
      await _pump(tester, _Planner(), _Consent());

      final double barY = tester
          .getTopLeft(find.byKey(const Key('split_step_label')))
          .dy;
      final double titleY = tester
          .getTopLeft(find.text(AppTexts.splitTitle))
          .dy;
      expect(titleY, greaterThan(barY));
    });
  });

  group('selaras mockup 10 (memuat)', () {
    Future<void> submitAndWait(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('split_submit')));
      await tester.pump();
    }

    testWidgets('ilustrasi, judul, keterangan, dan Batal', (tester) async {
      final _Planner planner = _Planner()..gate = Completer<SplitResult>();
      await _pump(tester, planner, _Consent());
      await submitAndWait(tester);

      expect(find.text(AppTexts.splitLoadingTitle), findsOneWidget);
      expect(find.text(AppTexts.splitLoadingSteps.first), findsOneWidget);
      for (int i = 0; i < 3; i++) {
        expect(find.byKey(Key('split_part_$i')), findsOneWidget);
      }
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
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('split_submit')), findsNothing);
    });

    testWidgets('usulan tiba: penutup memuat tampil dulu, lalu pratinjau', (
      tester,
    ) async {
      await _pump(tester, _Planner(), _Consent());
      await tester.tap(find.byKey(const Key('split_submit')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Penutup 850 ms belum selesai: pratinjau belum tampil.
      expect(find.text(AppTexts.splitLoadingTitle), findsOneWidget);
      expect(find.text('Laporan: susun kerangka'), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text(AppTexts.splitLoadingTitle), findsNothing);
      expect(find.text('Laporan: susun kerangka'), findsOneWidget);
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
  group('selaras mockup 11 (pratinjau)', () {
    Future<_Planner> preview(WidgetTester tester, {SplitResult? result}) async {
      final _Planner planner = _Planner()..result = result ?? _mockupFiveDays;
      await _pump(tester, planner, _Consent(), plans: _Plans(DateTime.now));
      await _fillAndSubmit(tester);
      return planner;
    }

    testWidgets('kepala: judul "Pratinjau jadwal" dan langkah 2 dari 3', (
      tester,
    ) async {
      await preview(tester);

      expect(find.text(AppTexts.splitPreviewTitle), findsOneWidget);
      expect(find.text(AppTexts.splitTitle), findsNothing);
      expect(find.text('Langkah 2 dari 3'), findsOneWidget);
    });

    testWidgets('banner ringkasan: Saran AI, sisa hari, rata-rata, Padat', (
      tester,
    ) async {
      await preview(tester);

      expect(find.text(AppTexts.splitAiLabel), findsOneWidget);
      final Finder panel = find.byKey(const Key('split_summary'));
      expect(
        find.descendant(
          of: panel,
          matching: find.text('Tersisa 5 hari, rata-rata 120 menit per hari'),
        ),
        findsOneWidget,
      );
      // 600 menit / 5 hari = 120 menit, tepat di batas "Padat".
      expect(
        find.descendant(of: panel, matching: find.text(AppTexts.splitDense)),
        findsOneWidget,
      );
      expect(find.text(AppTexts.splitPreviewIntro), findsOneWidget);
    });

    testWidgets('berjam dan bentrok: penanda di baris, jam berubah', (
      tester,
    ) async {
      const SplitResult timed = SplitResult(
        method: 'even_spread',
        aiText: true,
        items: <SplitItem>[
          SplitItem(
            date: '2026-12-06',
            portionPercent: 50,
            minutes: 120,
            title: 'Bagian pertama',
            description: '',
            startTime: '08:00',
            endTime: '10:00',
          ),
          SplitItem(
            date: '2026-12-07',
            portionPercent: 50,
            minutes: 120,
            title: 'Bagian kedua',
            description: '',
            startTime: '08:00',
            endTime: '10:00',
          ),
        ],
        skippedDates: <String>[],
        remainingToday: 5,
      );
      final _Planner planner = _Planner()..result = timed;
      await _pump(
        tester,
        planner,
        _Consent(),
        tasks: <Task>[
          makeTask(
            id: 'rapat',
            title: 'Rapat Himpunan',
            dueDate: '2026-12-07',
            startTime: '09:00',
            endTime: '09:30',
          ),
        ],
      );
      await _fillAndSubmit(tester);

      expect(find.text('Min, 6 Des, 08.00 - 10.00'), findsOneWidget);
      expect(find.text('Sen, 7 Des, 08.00 - 10.00'), findsOneWidget);
      expect(find.text('Bentrok dengan Rapat Himpunan 09.00.'), findsOneWidget);
      expect(find.byKey(const Key('split_panel_1')), findsNothing);
      await _open(tester, 1);
      expect(find.byKey(const Key('split_panel_1')), findsOneWidget);

      // Ubah porsi: jam selesai mengikuti menit (55% dari 240 = 132 menit).
      await tester.tap(find.byKey(const Key('split_step_up_1')));
      await tester.pumpAndSettle();
      expect(find.text('Sen, 7 Des, 08.00 - 10.12'), findsOneWidget);
    });

    testWidgets('rata-rata di bawah batas: tanpa penanda Padat', (
      tester,
    ) async {
      await preview(tester, result: _threeDays);

      expect(
        find.text('Tersisa 3 hari, rata-rata 60 menit per hari'),
        findsOneWidget,
      );
      expect(find.text(AppTexts.splitDense), findsNothing);
      expect(find.text(AppTexts.splitRelaxed), findsNothing);
    });

    testWidgets('teks cadangan: tanpa chip Saran AI, ada catatan cadangan', (
      tester,
    ) async {
      await preview(
        tester,
        result: const SplitResult(
          method: 'even_spread',
          aiText: false,
          items: <SplitItem>[
            SplitItem(
              date: '2026-12-06',
              portionPercent: 100,
              minutes: 60,
              title: 'Bagian 1 dari 1',
              description: '',
            ),
          ],
          skippedDates: <String>[],
          remainingToday: 3,
        ),
      );

      expect(find.text(AppTexts.splitAiLabel), findsNothing);
      expect(find.text(AppTexts.splitFallbackNote), findsOneWidget);
    });

    testWidgets('baris hari: tanggal dan perkiraan, porsi, judul, tenggat', (
      tester,
    ) async {
      await preview(tester);

      expect(find.text('Kam, 3 Des, ± 2 jam'), findsOneWidget);
      expect(find.text('Sab, 5 Des, ± 2,5 jam'), findsOneWidget);
      // Hari tenggat (8 Des): chip Tenggat di atas tanggal.
      expect(find.text('Tenggat'), findsOneWidget);
      expect(find.text('Sel, 8 Des, ± 1,5 jam'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('split_day_0')),
          matching: find.text('20%'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('split_day_2')),
          matching: find.text('25%'),
        ),
        findsOneWidget,
      );
      expect(find.text('Kerangka & kumpulkan data'), findsOneWidget);
      // Tanpa jam: tanpa pengingat dan tanpa kolom jam.
      expect(find.byKey(const Key('split_reminder_0')), findsNothing);
    });

    testWidgets('hari istirahat: kartu di antara hari yang berurutan', (
      tester,
    ) async {
      await preview(tester);

      final Finder rest = find.byKey(const Key('split_rest_2026-12-06'));
      expect(rest, findsOneWidget);
      expect(
        find.descendant(of: rest, matching: find.text('Min, 6 Des')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: rest, matching: find.text('Hari istirahat')),
        findsOneWidget,
      );
      final double saturday = tester
          .getTopLeft(find.byKey(const Key('split_day_2')))
          .dy;
      final double sunday = tester.getTopLeft(rest).dy;
      final double monday = tester
          .getTopLeft(find.byKey(const Key('split_day_3')))
          .dy;
      expect(saturday, lessThan(sunday));
      expect(sunday, lessThan(monday));
      // Hari istirahat tidak punya kontrol sunting.
      expect(
        find.descendant(of: rest, matching: find.byType(IconButton)),
        findsNothing,
      );
    });

    testWidgets('kartu tertutup tanpa stepper; satu kartu terbuka sekaligus', (
      tester,
    ) async {
      await preview(tester);

      expect(find.byKey(const Key('split_step_up_1')), findsNothing);
      expect(find.byKey(const Key('split_move_1')), findsNothing);

      await _open(tester, 1);
      expect(find.byKey(const Key('split_step_up_1')), findsOneWidget);
      expect(find.byKey(const Key('split_step_down_1')), findsOneWidget);
      expect(find.byKey(const Key('split_move_1')), findsOneWidget);
      expect(find.text(AppTexts.splitMoveDay), findsOneWidget);
      expect(find.byKey(const Key('split_remove_1')), findsOneWidget);

      await _open(tester, 2);
      expect(find.byKey(const Key('split_step_up_1')), findsNothing);
      expect(find.byKey(const Key('split_step_up_2')), findsOneWidget);

      await _close(tester);
      expect(find.byKey(const Key('split_step_up_2')), findsNothing);
    });

    testWidgets('deskripsi AI tampil hanya di kartu yang terbuka', (
      tester,
    ) async {
      await preview(tester);

      expect(find.text('Siapkan kerangka dan data praktikum.'), findsNothing);
      await _open(tester, 0);
      expect(find.text('Siapkan kerangka dan data praktikum.'), findsOneWidget);
    });

    testWidgets('stepper: porsi dan perkiraan waktu bergerak bersama', (
      tester,
    ) async {
      await preview(tester);
      await _open(tester, 2);

      await tester.tap(find.byKey(const Key('split_step_up_2')));
      await tester.pumpAndSettle();

      // 25% + 5 = 30% dari 600 menit = 180 menit.
      expect(
        tester.widget<Text>(find.byKey(const Key('split_portion_2'))).data,
        '30%',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('split_percent_2'))).data,
        '30%',
      );
      expect(find.text('Sab, 5 Des, ± 3 jam'), findsOneWidget);
      expect(find.text(AppTexts.splitTotalOff(105, 5)), findsOneWidget);
    });

    testWidgets('bilah bawah: Terapkan, Susun ulang, catatan metode', (
      tester,
    ) async {
      await preview(tester);

      expect(find.byKey(const Key('split_apply')), findsOneWidget);
      expect(find.text(AppTexts.splitApply), findsOneWidget);
      expect(find.text('Susun ulang'), findsOneWidget);
      expect(
        find.text(
          'Metode: dicicil bertahap, supaya tugas tidak menumpuk di hari '
          'terakhir.',
        ),
        findsOneWidget,
      );
      expect(find.text(AppTexts.splitQuotaLeft(7)), findsOneWidget);
      expect(find.text(AppTexts.splitTotalOk), findsNothing);
    });

    testWidgets('Susun ulang kembali ke formulir dengan isian utuh', (
      tester,
    ) async {
      await preview(tester);

      await tester.tap(find.byKey(const Key('split_edit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('split_submit')), findsOneWidget);
      expect(find.text('Laporan'), findsOneWidget);
      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
    });

    testWidgets('Terapkan mengirim menit yang mengikuti porsi', (tester) async {
      final DateTime start = DateTime(2026, 12, 6, 10);
      final _Plans plans = _Plans(() => start);
      final _Planner planner = _Planner()..result = _mockupFiveDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: plans,
        clock: () => start,
      );
      await _fillAndSubmit(tester);
      await _open(tester, 4);
      await tester.tap(find.byKey(const Key('split_step_down_4')));
      await tester.pumpAndSettle();
      await _open(tester, 0);
      await tester.tap(find.byKey(const Key('split_step_up_0')));
      await tester.pumpAndSettle();
      expect(find.text(AppTexts.splitTotalOk), findsNothing);

      await _close(tester);
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();

      final List<int> minutes = <int>[
        for (final PlanPartDraft part in plans.applied.single.parts)
          part.minutes,
      ];
      // 25%, 20%, 25%, 20%, 10% dari 600 menit.
      expect(minutes, <int>[150, 120, 150, 120, 60]);
    });

    testWidgets('teks 200% pada layar sempit: tanpa overflow, target 48dp', (
      tester,
    ) async {
      useNarrowScreenWithLargeText(tester);
      final _Planner planner = _Planner()..result = _mockupFiveDays;
      await _pump(
        tester,
        planner,
        _Consent(),
        tall: false,
        plans: _Plans(DateTime.now),
      );
      await tester.ensureVisible(find.byKey(const Key('split_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('split_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('split_edit_1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('split_apply')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectAccessibleTargets(tester);
    });
  });
  group('selaras mockup 16 dan 17', () {
    final DateTime start = DateTime(2026, 12, 6, 10);

    testWidgets('sukses: baris berjam "Min, 6 Des, 08.00 - 10.00"', (
      tester,
    ) async {
      final _Planner planner = _Planner()
        ..result = const SplitResult(
          method: 'even_spread',
          aiText: true,
          items: <SplitItem>[
            SplitItem(
              date: '2026-12-06',
              portionPercent: 100,
              minutes: 120,
              title: 'Bagian pertama',
              description: '',
              startTime: '08:00',
              endTime: '10:00',
            ),
          ],
          skippedDates: <String>[],
          remainingToday: 5,
        );
      await _pump(
        tester,
        planner,
        _Consent(),
        plans: _Plans(() => start),
        clock: () => start,
      );
      await _fillAndSubmit(tester);
      await tester.tap(find.byKey(const Key('split_apply')));
      await tester.pumpAndSettle();

      expect(find.text('Bagian pertama'), findsOneWidget);
      expect(find.text('Min, 6 Des, 08.00 - 10.00'), findsOneWidget);
    });

    testWidgets('gagal: langkah 1 dari 3, tombol kembali, tanpa judul kepala', (
      tester,
    ) async {
      final _Planner planner = _Planner()
        ..error = const ApiException(
          kind: ApiErrorKind.server,
          message: 'abaikan',
        );
      await _pump(tester, planner, _Consent(), clock: () => start);
      await _fillAndSubmit(tester);

      expect(find.text('Langkah 1 dari 3'), findsOneWidget);
      expect(find.byKey(const Key('split_back')), findsOneWidget);
      expect(find.text(AppTexts.splitTitle), findsNothing);
    });

    testWidgets('gagal: kartu "Tugas yang kamu isi" dan "Ubah"', (
      tester,
    ) async {
      final _Planner planner = _Planner()
        ..error = const ApiException(
          kind: ApiErrorKind.server,
          message: 'abaikan',
        );
      await _pump(tester, planner, _Consent(), clock: () => start);
      await _fillAndSubmit(tester);

      expect(find.text(AppTexts.splitInputTitle), findsOneWidget);
      expect(find.text('Laporan'), findsOneWidget);
      expect(find.text('6–8 Des, 1 jam per hari'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('split_edit')),
          matching: find.text('Ubah'),
        ),
        findsOneWidget,
      );
      expect(find.text(AppTexts.splitEditInput), findsNothing);
      expect(find.byKey(const Key('split_retry')), findsOneWidget);
      expect(find.byKey(const Key('split_manual')), findsOneWidget);
    });

    testWidgets('gagal: teks 200%, tanpa overflow, target 48dp', (
      tester,
    ) async {
      useNarrowScreenWithLargeText(tester);
      final _Planner planner = _Planner()
        ..error = const ApiException(
          kind: ApiErrorKind.server,
          message: 'abaikan',
        );
      await _pump(tester, planner, _Consent(), clock: () => start, tall: false);
      await tester.ensureVisible(find.byKey(const Key('split_submit')));
      await _fillAndSubmit(tester);

      expect(find.byKey(const Key('split_retry')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectAccessibleTargets(tester);
    });
  });
}
