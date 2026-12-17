import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/plan_repository.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';
import 'package:relaxplan/features/planner/state/plan_draft_builder.dart';
import 'package:relaxplan/features/planner/state/split_conflicts.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_form_validation.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

import '../tasks/task_fixtures.dart';

SplitItem _item(
  String date,
  int percent, {
  int minutes = 120,
  String? start = '19:00',
  String? end = '21:00',
}) => SplitItem(
  date: date,
  portionPercent: percent,
  minutes: minutes,
  title: 'Bagian $date',
  description: '',
  startTime: start,
  endTime: end,
);

SplitResult _result(List<SplitItem> items) => SplitResult(
  method: 'even_spread',
  aiText: true,
  items: items,
  skippedDates: const <String>[],
  remainingToday: 9,
  preferredPeriod: StudyPeriod.evening,
);

Map<String, Object?> _json({
  String? start = '19:00',
  String? end = '21:00',
  bool withTimes = true,
}) => <String, Object?>{
  'date': '2026-12-07',
  'portion_percent': 100,
  'minutes': 120,
  'title': 'Bagian 1 dari 1',
  'description': '',
  if (withTimes) 'start_time': start,
  if (withTimes) 'end_time': end,
};

void main() {
  group('SplitRequest', () {
    const SplitRequest base = SplitRequest(
      title: 'Laporan',
      categoryId: null,
      startDate: '2026-12-06',
      deadline: '2026-12-08',
      minutesPerDay: 120,
      skipWeekdays: <int>[],
      note: null,
    );

    test('tanpa periode: kunci preferred_period tidak dikirim', () {
      expect(base.toJson().containsKey('preferred_period'), isFalse);
    });

    test('dengan periode: dikirim sebagai kunci server', () {
      final SplitRequest request = SplitRequest(
        title: base.title,
        categoryId: null,
        startDate: base.startDate,
        deadline: base.deadline,
        minutesPerDay: 120,
        skipWeekdays: const <int>[],
        note: null,
        preferredPeriod: StudyPeriod.afternoon,
      );
      expect(request.toJson()['preferred_period'], 'afternoon');
    });

    test('toRequest membawa periode dari isian', () {
      final SplitDraft draft = const SplitDraft(
        title: 'Laporan',
        startDate: '2026-12-06',
        deadline: '2026-12-08',
      ).withPeriod(StudyPeriod.noon);
      expect(
        SplitFormValidator.toRequest(draft)?.toJson()['preferred_period'],
        'noon',
      );
    });
  });

  group('SplitItem.tryParse', () {
    test('jam sah dibaca', () {
      final SplitItem? item = SplitItem.tryParse(_json());
      expect(item?.startTime, '19:00');
      expect(item?.endTime, '21:00');
    });

    test('tanpa jam: keduanya null (server lama atau tanpa periode)', () {
      final SplitItem? item = SplitItem.tryParse(_json(withTimes: false));
      expect(item, isNotNull);
      expect(item?.startTime, isNull);
      expect(item?.endTime, isNull);
    });

    test('jam tidak sah ditolak', () {
      expect(SplitItem.tryParse(_json(start: '7pm')), isNull);
      expect(SplitItem.tryParse(_json(end: null)), isNull);
      expect(SplitItem.tryParse(_json(start: '21:00', end: '19:00')), isNull);
    });
  });

  group('SplitPreview dan jam', () {
    test('menit berubah: jam mulai tetap, selesai mengikuti', () {
      final SplitPreview preview = SplitPreview.fromResult(
        _result(<SplitItem>[_item('2026-12-06', 50), _item('2026-12-07', 50)]),
      );
      final SplitPreview next = preview.stepPortion(0, 10);
      expect(next.items.first.portionPercent, 60);
      expect(next.items.first.minutes, 144);
      expect(next.items.first.startTime, '19:00');
      expect(next.items.first.endTime, '21:24');
      expect(next.items.last.endTime, '21:00');
    });

    test('selesai paling akhir 23.59', () {
      final SplitPreview preview = SplitPreview.fromResult(
        _result(<SplitItem>[
          _item('2026-12-06', 50, minutes: 300, start: '21:00', end: '23:59'),
          _item('2026-12-07', 50, minutes: 300, start: '21:00', end: '23:59'),
        ]),
      );
      expect(preview.stepPortion(0, 10).items.first.endTime, '23:59');
    });

    test('tanpa jam: tetap tanpa jam', () {
      final SplitPreview preview = SplitPreview.fromResult(
        _result(<SplitItem>[
          _item('2026-12-06', 50, start: null, end: null),
          _item('2026-12-07', 50, start: null, end: null),
        ]),
      );
      final SplitItem moved = preview.stepPortion(0, 5).items.first;
      expect(moved.startTime, isNull);
      expect(moved.endTime, isNull);
    });

    test('pindah tanggal tidak mengubah jam', () {
      final SplitPreview preview = SplitPreview.fromResult(
        _result(<SplitItem>[_item('2026-12-06', 100)]),
      );
      final SplitItem moved = preview.moveDay(0, '2026-12-09').items.single;
      expect(moved.startTime, '19:00');
      expect(moved.endTime, '21:00');
    });
  });

  group('PlanDraftBuilder dan jam', () {
    PlanDraft build(Set<int> offsets, SplitResult result) {
      return PlanDraftBuilder.build(
        draft: const SplitDraft(
          title: 'Laporan',
          startDate: '2026-12-06',
          deadline: '2026-12-08',
        ).copyWith(reminderOffsets: offsets),
        result: result,
        preview: SplitPreview.fromResult(result),
        titleMaxChars: 120,
      );
    }

    test('jam dan pengingat diteruskan; pengingat urut menurun', () {
      final PlanDraft plan = build(<int>{
        30,
        1440,
        60,
      }, _result(<SplitItem>[_item('2026-12-06', 100)]));
      expect(plan.reminderOffsets, '1440,60,30');
      expect(plan.parts.single.startTime, '19:00');
      expect(plan.parts.single.endTime, '21:00');
    });

    test('pengingat kosong: null (ikut pengaturan global)', () {
      final PlanDraft plan = build(
        const <int>{},
        _result(<SplitItem>[_item('2026-12-06', 100)]),
      );
      expect(plan.reminderOffsets, isNull);
    });
  });

  group('PlanRepository.apply dengan jam', () {
    late AppDatabase db;
    late PlanRepository plans;
    int counter = 0;

    setUp(() {
      counter = 0;
      db = AppDatabase(NativeDatabase.memory());
      String newId() => 'id-${++counter}';
      DateTime clock() => DateTime.utc(2026, 12, 6, 9, 30);
      plans = PlanRepository(
        db,
        Outbox(db, newId: newId, clock: clock),
        newId: newId,
        clock: clock,
      );
    });

    tearDown(() => db.close());

    test(
      'tugas hasil memakai jam blok, tenggat = jam selesai, pengingat',
      () async {
        await plans.apply(
          const PlanDraft(
            title: 'Laporan',
            categoryId: null,
            startDate: '2026-12-06',
            endDate: '2026-12-07',
            minutesPerDay: 120,
            skipWeekdays: null,
            methodKey: 'even_spread',
            aiText: true,
            reminderOffsets: '60,30',
            parts: <PlanPartDraft>[
              PlanPartDraft(
                date: '2026-12-06',
                portionPercent: 50,
                minutes: 120,
                title: 'Satu',
                description: null,
                startTime: '19:00',
                endTime: '21:00',
              ),
              PlanPartDraft(
                date: '2026-12-07',
                portionPercent: 50,
                minutes: 120,
                title: 'Dua',
                description: null,
                startTime: '19:00',
                endTime: '21:00',
              ),
            ],
          ),
        );
        final List<Task> tasks = await db.select(db.tasks).get();
        expect(tasks, hasLength(2));
        for (final Task task in tasks) {
          expect(task.startTime, '19:00');
          expect(task.endTime, '21:00');
          expect(task.dueTime, '21:00');
          expect(task.reminderOffsets, '60,30');
        }
      },
    );
  });

  group('SplitConflicts', () {
    final List<SplitItem> items = <SplitItem>[
      _item('2026-12-06', 50),
      _item('2026-12-07', 50),
    ];

    test('beririsan pada hari yang sama: bentrok', () {
      final Set<String> dates = SplitConflicts.dates(
        items: items,
        existing: <Task>[
          makeTask(
            id: 'a',
            dueDate: '2026-12-06',
            startTime: '20:30',
            endTime: '22:00',
          ),
        ],
      );
      expect(dates, <String>{'2026-12-06'});
    });

    test('bersentuhan, hari lain, selesai, atau tanpa jam: tidak bentrok', () {
      final Set<String> dates = SplitConflicts.dates(
        items: items,
        existing: <Task>[
          makeTask(
            id: 'touch',
            dueDate: '2026-12-06',
            startTime: '21:00',
            endTime: '22:00',
          ),
          makeTask(
            id: 'other',
            dueDate: '2026-12-08',
            startTime: '19:00',
            endTime: '21:00',
          ),
          makeTask(
            id: 'done',
            dueDate: '2026-12-07',
            startTime: '19:00',
            endTime: '21:00',
            status: TaskStatus.done,
          ),
          makeTask(id: 'untimed', dueDate: '2026-12-07'),
        ],
      );
      expect(dates, isEmpty);
    });

    test('byDate: memuat judul dan jam mulai tugas yang bentrok', () {
      final Map<String, SplitConflict> found = SplitConflicts.byDate(
        items: items,
        existing: <Task>[
          makeTask(
            id: 'a',
            title: 'Rapat Himpunan',
            dueDate: '2026-12-06',
            startTime: '20:30',
            endTime: '22:00',
          ),
        ],
      );
      expect(found.keys, <String>['2026-12-06']);
      expect(found['2026-12-06']?.title, 'Rapat Himpunan');
      expect(found['2026-12-06']?.startTime, '20:30');
    });

    test('blok lama tanpa jam selesai dianggap 60 menit', () {
      final Set<String> dates = SplitConflicts.dates(
        items: items,
        existing: <Task>[
          makeTask(id: 'a', dueDate: '2026-12-07', startTime: '18:30'),
        ],
      );
      expect(dates, <String>{'2026-12-07'});
    });

    test('usulan tanpa jam tidak pernah bentrok', () {
      final Set<String> dates = SplitConflicts.dates(
        items: <SplitItem>[_item('2026-12-06', 100, start: null, end: null)],
        existing: <Task>[
          makeTask(
            id: 'a',
            dueDate: '2026-12-06',
            startTime: '08:00',
            endTime: '09:00',
          ),
        ],
      );
      expect(dates, isEmpty);
    });
  });
}
