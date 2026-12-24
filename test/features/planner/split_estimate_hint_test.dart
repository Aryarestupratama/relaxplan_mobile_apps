import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_minutes_suggestion.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/planner/ui/split_estimate_hint.dart';
import 'package:relaxplan/features/planner/ui/split_preview_view.dart';

// 6 Desember 2026 adalah hari Minggu.
const String _today = '2026-12-06';

SplitEstimateStatus _status({
  required int minutes,
  bool edited = false,
  Set<int> skip = const <int>{},
}) {
  final SplitDraft draft = SplitDraft(
    startDate: _today,
    deadline: '2026-12-10', // 5 hari
    minutes: minutes,
    skipWeekdays: skip,
    estimateMinutes: 600,
    minutesEdited: edited,
  );
  return SplitMinutesSuggestion.statusOf(draft, today: _today)!;
}

Future<void> _pumpHint(
  WidgetTester tester,
  SplitEstimateStatus status,
  int minutes, {
  VoidCallback? onUse,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: RbTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: SplitEstimateHint(
            status: status,
            minutes: minutes,
            onUseSuggested: onUse ?? () {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('SplitEstimateStatus', () {
    test('cukup, kurang, dan tanpa tenggat', () {
      expect(_status(minutes: 120).planMinutes, 600);
      expect(_status(minutes: 120).enough, isTrue);
      expect(_status(minutes: 60).planMinutes, 300);
      expect(_status(minutes: 60).short, isTrue);
      expect(_status(minutes: 120).suggestedMinutes, 120);

      const SplitDraft noDeadline = SplitDraft(
        startDate: _today,
        estimateMinutes: 600,
      );
      final SplitEstimateStatus open = SplitMinutesSuggestion.statusOf(
        noDeadline,
        today: _today,
      )!;
      expect(open.planMinutes, isNull);
      expect(open.enough, isFalse);
      expect(open.short, isFalse);
    });

    test('tanpa estimasi atau di luar batas tidak ada status', () {
      for (final int? bad in <int?>[null, 0, 1441]) {
        final SplitDraft draft = SplitDraft(
          startDate: _today,
          deadline: '2026-12-10',
          estimateMinutes: bad,
        );
        expect(SplitMinutesSuggestion.statusOf(draft, today: _today), isNull);
      }
    });
  });

  group('SplitEstimateHint', () {
    testWidgets('usulan utuh: keterangan dan baris cukup', (t) async {
      await _pumpHint(t, _status(minutes: 120), 120);

      expect(find.text(AppTexts.splitEstimateSuggested), findsOneWidget);
      expect(find.text(AppTexts.splitPlanEnough(600)), findsOneWidget);
      expect(find.byKey(const Key('split_estimate_restore')), findsNothing);
      expect(find.byKey(const Key('split_shortfall')), findsNothing);
    });

    testWidgets('diubah sendiri: tombol kembalikan memanggil saran', (t) async {
      int used = 0;
      await _pumpHint(
        t,
        _status(minutes: 150, edited: true),
        150,
        onUse: () => used++,
      );

      expect(find.text(AppTexts.splitMinutesEdited), findsOneWidget);
      expect(find.text(AppTexts.splitEstimateSuggested), findsNothing);
      await t.tap(find.byKey(const Key('split_estimate_restore')));
      expect(used, 1);
    });

    testWidgets('kurang: baris peringatan dengan Pakai usulan', (t) async {
      int used = 0;
      await _pumpHint(
        t,
        _status(minutes: 30, edited: true),
        30,
        onUse: () => used++,
      );

      expect(find.byKey(const Key('split_shortfall')), findsOneWidget);
      expect(find.text(AppTexts.splitShortfallTitle(150, 600)), findsOneWidget);
      expect(find.text(AppTexts.splitPlanEnough(150)), findsNothing);
      expect(find.text('Pakai 2 jam'), findsOneWidget);
      await t.tap(find.byKey(const Key('split_shortfall_use')));
      expect(used, 1);
    });
  });

  group('Pratinjau', () {
    SplitResult result({Object? shortfall}) =>
        SplitResult.tryParse(<String, Object?>{
          'method': 'even_spread',
          'ai_text': true,
          'items': <Object?>[
            <String, Object?>{
              'date': '2026-12-15',
              'portion_percent': 50,
              'minutes': 75,
              'title': 'Kerangka',
              'description': '',
            },
            <String, Object?>{
              'date': '2026-12-16',
              'portion_percent': 50,
              'minutes': 75,
              'title': 'Olah data',
              'description': '',
            },
          ],
          'skipped': <Object?>[],
          'remaining_today': 9,
          'estimate_shortfall_minutes': shortfall,
        })!;

    Future<void> pump(
      WidgetTester tester,
      SplitResult r,
      VoidCallback onEdit,
    ) async {
      await initializeDateFormatting('id');
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: RbTheme.light(),
          locale: const Locale('id'),
          supportedLocales: const <Locale>[Locale('id')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: SplitPreviewView(
              result: r,
              preview: SplitPreview.fromResult(r),
              now: DateTime(2026, 12, 14, 10),
              onStep: (_, _) {},
              onStart: (_, _) {},
              onEnd: (_, _) {},
              onMove: (_) {},
              onRemove: (_) {},
              onEvenOut: () {},
              onEdit: onEdit,
              onApply: () {},
            ),
          ),
        ),
      );
    }

    testWidgets('kekurangan dari server tampil dan Tambah waktu kembali', (
      tester,
    ) async {
      int back = 0;
      await pump(tester, result(shortfall: 210), () => back++);

      expect(find.byKey(const Key('split_preview_shortfall')), findsOneWidget);
      expect(find.text(AppTexts.splitShortfallTitle(150, 360)), findsOneWidget);
      await tester.tap(find.byKey(const Key('split_preview_add_time')));
      expect(back, 1);
      // Peringatan tidak memblokir Terapkan.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('split_apply')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('tanpa kekurangan, kartu tidak tampil', (tester) async {
      await pump(tester, result(), () {});
      expect(find.byKey(const Key('split_preview_shortfall')), findsNothing);
    });
  });
}
