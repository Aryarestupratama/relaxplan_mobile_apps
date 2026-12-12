import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/plan_draft_builder.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';

SplitItem _item(
  String date,
  int portion, {
  int minutes = 60,
  String title = 'Judul',
  String description = '',
}) {
  return SplitItem(
    date: date,
    portionPercent: portion,
    minutes: minutes,
    title: title,
    description: description,
  );
}

SplitResult _result(List<SplitItem> items, {bool aiText = true}) {
  return SplitResult(
    method: 'even_spread',
    aiText: aiText,
    items: items,
    skippedDates: const <String>[],
    remainingToday: 8,
  );
}

SplitDraft _draft({
  String title = 'Laporan',
  String? deadline = '2026-12-08',
  Set<int> skip = const <int>{},
}) {
  return SplitDraft(
    title: title,
    startDate: '2026-12-06',
    deadline: deadline,
    minutesText: '60',
    skipWeekdays: skip,
  ).withCategory('cat-1');
}

PlanDraft _build(
  SplitDraft draft,
  SplitResult result, {
  SplitPreview? preview,
  int titleMax = 120,
}) {
  return PlanDraftBuilder.build(
    draft: draft,
    result: result,
    preview: preview ?? SplitPreview.fromResult(result),
    titleMaxChars: titleMax,
  );
}

void main() {
  final SplitResult three = _result(<SplitItem>[
    _item('2026-12-06', 34, title: 'Satu', description: 'Mulai dari awal.'),
    _item('2026-12-07', 33, title: 'Dua'),
    _item('2026-12-08', 33, title: 'Tiga'),
  ]);

  group('rencana', () {
    test('menyalin isian dan jawaban server', () {
      final PlanDraft plan = _build(_draft(), three);

      expect(plan.title, 'Laporan');
      expect(plan.categoryId, 'cat-1');
      expect(plan.startDate, '2026-12-06');
      expect(plan.endDate, '2026-12-08');
      expect(plan.minutesPerDay, 60);
      expect(plan.methodKey, 'even_spread');
      expect(plan.aiText, isTrue);
      expect(plan.skipWeekdays, isNull);
    });

    test('hari dilewati diurutkan dan dipisah koma', () {
      final PlanDraft plan = _build(_draft(skip: <int>{7, 6}), three);
      expect(plan.skipWeekdays, '6,7');
    });

    test('rentang mengikuti bagian paling awal dan tenggat', () {
      final SplitResult late = _result(<SplitItem>[
        _item('2026-12-07', 50),
        _item('2026-12-08', 50),
      ]);
      final PlanDraft plan = _build(_draft(deadline: '2026-12-10'), late);
      expect(plan.startDate, '2026-12-07');
      expect(plan.endDate, '2026-12-10');
    });

    test('tanpa tenggat, rentang berakhir di bagian terakhir', () {
      final PlanDraft plan = _build(_draft(deadline: null), three);
      expect(plan.endDate, '2026-12-08');
    });

    test('menit per hari dipotong ke 15..720 (OQ-P34)', () {
      SplitResult one(int minutes) =>
          _result(<SplitItem>[_item('2026-12-06', 100, minutes: minutes)]);

      expect(_build(_draft(), one(10)).minutesPerDay, 15);
      expect(_build(_draft(), one(15)).minutesPerDay, 15);
      expect(_build(_draft(), one(720)).minutesPerDay, 720);
      expect(_build(_draft(), one(1440)).minutesPerDay, 720);
    });

    test('estimasi tugas tetap menit sebenarnya walau rencana dipotong', () {
      final PlanDraft plan = _build(
        _draft(),
        _result(<SplitItem>[_item('2026-12-06', 100, minutes: 10)]),
      );
      expect(plan.minutesPerDay, 15);
      expect(plan.parts.single.minutes, 10);
    });

    test('judul rencana dipotong ke batas server', () {
      final PlanDraft plan = _build(
        _draft(title: 'a' * 130),
        three,
        titleMax: 120,
      );
      expect(plan.title.runes.length, 120);
    });
  });

  group('bagian', () {
    test('urut menurut tanggal dengan porsi, menit, dan deskripsi', () {
      final PlanDraft plan = _build(_draft(), three);

      expect(plan.parts, hasLength(3));
      expect(plan.parts.map((PlanPartDraft p) => p.date).toList(), <String>[
        '2026-12-06',
        '2026-12-07',
        '2026-12-08',
      ]);
      expect(plan.parts.first.portionPercent, 34);
      expect(plan.parts.first.minutes, 60);
      expect(plan.parts.first.title, 'Satu');
      expect(plan.parts.first.description, 'Mulai dari awal.');
      expect(plan.parts[1].description, isNull);
    });

    test('mengikuti suntingan pratinjau: hapus hari dan pindah hari', () {
      final SplitPreview edited = SplitPreview.fromResult(three)
          .removeDay(1)
          .moveDay(1, '2026-12-09')
          .evenOut();
      final PlanDraft plan = _build(
        _draft(deadline: '2026-12-09'),
        three,
        preview: edited,
      );

      expect(plan.parts, hasLength(2));
      expect(plan.parts.map((PlanPartDraft p) => p.date).toList(), <String>[
        '2026-12-06',
        '2026-12-09',
      ]);
      expect(
        plan.parts.map((PlanPartDraft p) => p.portionPercent).toList(),
        <int>[50, 50],
      );
      expect(plan.endDate, '2026-12-09');
    });

    test('deskripsi dipotong ke 2000 karakter', () {
      final PlanDraft plan = _build(
        _draft(),
        _result(<SplitItem>[_item('2026-12-06', 100, description: 'x' * 2100)]),
      );
      expect(plan.parts.single.description?.runes.length, 2000);
    });

    test('teks AI dipakai apa adanya', () {
      final PlanDraft plan = _build(_draft(), three);
      expect(plan.parts.map((PlanPartDraft p) => p.title).toList(), <String>[
        'Satu',
        'Dua',
        'Tiga',
      ]);
    });

    test('teks cadangan diberi nama tugas dan nomor menurut urutan akhir', () {
      final SplitResult fallback = _result(<SplitItem>[
        _item('2026-12-06', 34, title: 'Bagian 1 dari 3'),
        _item('2026-12-07', 33, title: 'Bagian 2 dari 3'),
        _item('2026-12-08', 33, title: 'Bagian 3 dari 3'),
      ], aiText: false);
      final SplitPreview edited = SplitPreview.fromResult(fallback)
          .removeDay(1);
      final PlanDraft plan = _build(_draft(), fallback, preview: edited);

      expect(plan.aiText, isFalse);
      expect(plan.parts.map((PlanPartDraft p) => p.title).toList(), <String>[
        'Laporan: Bagian 1 dari 2',
        'Laporan: Bagian 2 dari 2',
      ]);
    });

    test('judul cadangan tidak melewati batas karakter', () {
      final SplitResult fallback = _result(<SplitItem>[
        _item('2026-12-06', 100, title: 'Bagian 1 dari 1'),
      ], aiText: false);
      final PlanDraft plan = _build(
        _draft(title: 'b' * 120),
        fallback,
        titleMax: 120,
      );
      final String title = plan.parts.single.title;
      expect(title.runes.length, lessThanOrEqualTo(120));
      expect(title.endsWith(': Bagian 1 dari 1'), isTrue);
    });
  });
}
