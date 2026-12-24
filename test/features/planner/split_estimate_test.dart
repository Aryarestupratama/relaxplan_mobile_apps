import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_form_validation.dart';
import 'package:relaxplan/features/planner/state/split_minutes_suggestion.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

// 6 Desember 2026 adalah hari Minggu (ISO 7).
const String _today = '2026-12-06';

int? _suggest({
  int? estimate,
  String start = _today,
  String? deadline,
  Set<int> skip = const <int>{},
}) => SplitMinutesSuggestion.suggest(
  estimateMinutes: estimate,
  startDate: start,
  deadline: deadline,
  skipWeekdays: skip,
  today: _today,
);

JsonMap _data({Object? shortfall = _absent}) => <String, Object?>{
  'method': 'even_spread',
  'ai_text': true,
  'total_days': 1,
  'items': <Object?>[
    <String, Object?>{
      'date': '2026-12-06',
      'portion_percent': 100,
      'minutes': 60,
      'title': 'Mulai',
      'description': '',
    },
  ],
  'skipped': <Object?>[],
  'remaining_today': 9,
  if (shortfall != _absent) 'estimate_shortfall_minutes': shortfall,
};

const Object _absent = Object();

ProviderContainer _container(SplitPrefill prefill) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
    ],
  );
  addTearDown(container.dispose);
  // Menjaga notifier autoDispose tetap hidup selama tes.
  container.listen(splitControllerProvider(prefill), (_, _) {});
  return container;
}

void main() {
  group('SplitMinutesSuggestion', () {
    test('estimasi dibagi hari tersedia, naik ke kelipatan 30', () {
      // 5 hari (Min 6 sampai Kam 10).
      expect(_suggest(estimate: 600, deadline: '2026-12-10'), 120);
      expect(_suggest(estimate: 100, deadline: '2026-12-10'), 30);
      expect(_suggest(estimate: 151, deadline: '2026-12-10'), 60);
    });

    test('hari dilewati tidak dihitung', () {
      // Minggu dilewati: 4 hari tersedia.
      expect(
        _suggest(estimate: 600, deadline: '2026-12-10', skip: <int>{7}),
        150,
      );
    });

    test('paling kecil 30, paling besar 720', () {
      expect(_suggest(estimate: 10, deadline: _today), 30);
      expect(_suggest(estimate: 1440, deadline: _today), 720);
    });

    test('tanggal mulai yang sudah lewat dihitung dari hari ini', () {
      expect(
        _suggest(estimate: 600, start: '2026-12-01', deadline: '2026-12-10'),
        120,
      );
    });

    test('null bila tidak dapat dihitung', () {
      expect(_suggest(deadline: '2026-12-10'), isNull);
      expect(_suggest(estimate: 600), isNull);
      expect(_suggest(estimate: 0, deadline: '2026-12-10'), isNull);
      expect(_suggest(estimate: 1441, deadline: '2026-12-10'), isNull);
      expect(_suggest(estimate: 600, deadline: '2026-12-05'), isNull);
      expect(_suggest(estimate: 600, deadline: _today, skip: <int>{7}), isNull);
    });
  });

  group('permintaan dan hasil', () {
    const SplitRequest base = SplitRequest(
      title: 'Laporan',
      categoryId: null,
      startDate: _today,
      deadline: '2026-12-10',
      minutesPerDay: 60,
      skipWeekdays: <int>[],
      note: null,
    );

    test('estimate_minutes dikirim hanya bila terisi', () {
      expect(base.toJson().containsKey('estimate_minutes'), isFalse);
      const SplitRequest withEstimate = SplitRequest(
        title: 'Laporan',
        categoryId: null,
        startDate: _today,
        deadline: '2026-12-10',
        minutesPerDay: 60,
        skipWeekdays: <int>[],
        note: null,
        estimateMinutes: 300,
      );
      expect(withEstimate.toJson()['estimate_minutes'], 300);
    });

    test(
      'estimate_shortfall_minutes dibaca; hilang atau bukan positif null',
      () {
        int? read(Object? shortfall) =>
            SplitResult.tryParse(_data(shortfall: shortfall))
                ?.estimateShortfallMinutes;

        expect(read(375), 375);
        expect(SplitResult.tryParse(_data())?.estimateShortfallMinutes, isNull);
        expect(SplitResult.tryParse(_data()), isNotNull);
        expect(read(null), isNull);
        expect(read(0), isNull);
        expect(read('x'), isNull);
      },
    );
  });

  group('validasi estimasi', () {
    const SplitDraft valid = SplitDraft(
      title: 'Laporan',
      startDate: _today,
      deadline: '2026-12-10',
    );

    SplitFormErrors validate(SplitDraft draft) => SplitFormValidator.validate(
      draft,
      today: _today,
      limits: SplitLimits.fallback,
    );

    test('1 sampai 1440 sah, selain itu galat', () {
      for (final int good in <int>[1, 300, 1440]) {
        final SplitDraft draft = SplitDraft(
          title: 'Laporan',
          startDate: _today,
          deadline: '2026-12-10',
          estimateMinutes: good,
        );
        expect(validate(draft).estimate, isNull, reason: '$good');
      }
      for (final int bad in <int>[0, -5, 1441]) {
        final SplitDraft draft = SplitDraft(
          title: 'Laporan',
          startDate: _today,
          deadline: '2026-12-10',
          estimateMinutes: bad,
        );
        expect(validate(draft).estimate, AppTexts.errorEstimateInvalid);
        expect(validate(draft).hasAny, isTrue);
      }
      expect(validate(valid).estimate, isNull);
    });

    test('toRequest membawa estimasi', () {
      const SplitDraft draft = SplitDraft(
        title: 'Laporan',
        startDate: _today,
        deadline: '2026-12-10',
        estimateMinutes: 300,
      );
      expect(SplitFormValidator.toRequest(draft)?.estimateMinutes, 300);
      expect(SplitFormValidator.toRequest(valid)?.estimateMinutes, isNull);
    });

    test('422 estimate_minutes dibaca dari server', () {
      final SplitFormErrors errors = SplitFormErrors.fromServer(
        <String, List<String>>{
          'estimate_minutes': <String>['Estimasi antara 1 dan 1440 menit.'],
        },
      );
      expect(errors.estimate, 'Estimasi antara 1 dan 1440 menit.');
      expect(errors.hasAny, isTrue);
    });
  });

  group('SplitController', () {
    const SplitPrefill prefill = SplitPrefill(
      title: 'Laporan',
      deadline: '2026-12-10',
      estimateMinutes: 600,
    );

    test('waktu per hari terisi dari estimasi', () {
      final ProviderContainer container = _container(prefill);
      final SplitDraft draft = container
          .read(splitControllerProvider(prefill))
          .draft;
      expect(draft.minutes, 120);
      expect(draft.estimateMinutes, 600);
      expect(draft.minutesEdited, isFalse);
    });

    test('tanpa estimasi tetap memakai bawaan 60', () {
      const SplitPrefill none = SplitPrefill(deadline: '2026-12-10');
      final ProviderContainer container = _container(none);
      expect(container.read(splitControllerProvider(none)).draft.minutes, 60);
    });

    test('dihitung ulang saat tenggat dan hari dilewati berubah', () {
      final ProviderContainer container = _container(prefill);
      final SplitController controller = container.read(
        splitControllerProvider(prefill).notifier,
      );
      SplitDraft draft() =>
          container.read(splitControllerProvider(prefill)).draft;

      controller.edit(draft().copyWith(deadline: '2026-12-11'));
      expect(draft().minutes, 120); // 6 hari: 100 naik ke 120

      controller.edit(draft().copyWith(skipWeekdays: <int>{7}));
      expect(draft().minutes, 120); // 5 hari tersedia

      controller.edit(draft().copyWith(startDate: '2026-12-08'));
      expect(draft().minutes, 150); // Selasa sampai Jumat: 4 hari
      expect(draft().minutesEdited, isFalse);
    });

    test('setelah diubah manual tidak ditimpa lagi', () {
      final ProviderContainer container = _container(prefill);
      final SplitController controller = container.read(
        splitControllerProvider(prefill).notifier,
      );
      SplitDraft draft() =>
          container.read(splitControllerProvider(prefill)).draft;

      controller.edit(draft().copyWith(minutes: 90));
      expect(draft().minutes, 90);
      expect(draft().minutesEdited, isTrue);

      controller.edit(draft().copyWith(deadline: '2026-12-20'));
      expect(draft().minutes, 90);
      controller.edit(draft().copyWith(skipWeekdays: <int>{1, 2}));
      expect(draft().minutes, 90);
    });

    test('tanpa estimasi, perubahan tanggal tidak mengubah menit', () {
      const SplitPrefill none = SplitPrefill(deadline: '2026-12-10');
      final ProviderContainer container = _container(none);
      final SplitController controller = container.read(
        splitControllerProvider(none).notifier,
      );
      controller.edit(
        container
            .read(splitControllerProvider(none))
            .draft
            .copyWith(deadline: '2026-12-20'),
      );
      expect(container.read(splitControllerProvider(none)).draft.minutes, 60);
    });

    test(
      'useSuggestedMinutes mengembalikan usulan dan membuka hitung ulang',
      () {
        final ProviderContainer container = _container(prefill);
        final SplitController controller = container.read(
          splitControllerProvider(prefill).notifier,
        );
        SplitDraft draft() =>
            container.read(splitControllerProvider(prefill)).draft;

        controller.edit(draft().copyWith(minutes: 30));
        expect(draft().minutesEdited, isTrue);
        expect(controller.estimateStatus()?.short, isTrue);

        controller.useSuggestedMinutes();
        expect(draft().minutes, 120);
        expect(draft().minutesEdited, isFalse);
        expect(controller.estimateStatus()?.enough, isTrue);

        // Hitung ulang berjalan lagi setelah kembali ke saran.
        controller.edit(draft().copyWith(deadline: '2026-12-08'));
        expect(draft().minutes, 210);
      },
    );

    test('tenggat baru mengisi usulan bila awalnya kosong', () {
      const SplitPrefill noDeadline = SplitPrefill(estimateMinutes: 600);
      final ProviderContainer container = _container(noDeadline);
      final SplitController controller = container.read(
        splitControllerProvider(noDeadline).notifier,
      );
      expect(
        container.read(splitControllerProvider(noDeadline)).draft.minutes,
        60,
      );
      controller.edit(
        container
            .read(splitControllerProvider(noDeadline))
            .draft
            .copyWith(deadline: '2026-12-10'),
      );
      expect(
        container.read(splitControllerProvider(noDeadline)).draft.minutes,
        120,
      );
    });
  });
}
