import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';

/// Uji skala TASK-P042 (OQ-AP5): batas 200 pengingat dan jendela 30 hari
/// untuk pengguna dengan banyak tugas. Semua murni (tanpa perangkat); uji di
/// perangkat nyata ada di panduan manual task ini.

const String _defaultOffsets = '1440,60,0';

/// Alarm sistem palsu: menyimpan alarm yang menunggu per ID, menolak alarm
/// baru bila sudah penuh (meniru `Maximum limit of concurrent alarms`), dan
/// mencatat puncak jumlah alarm serta jumlah panggilan.
class _ScalePlatform implements ReminderPlatform {
  _ScalePlatform({this.maxPending = 500});

  final int maxPending;
  final Map<int, ReminderRequest> pending = <int, ReminderRequest>{};
  int scheduleCalls = 0;
  int cancelCalls = 0;
  int peak = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<ReminderCapabilities> capabilities() async =>
      const ReminderCapabilities(
        exactAlarmsAllowed: false,
        timezoneId: 'Asia/Jakarta',
      );

  @override
  Future<bool> schedule(ReminderRequest request) async {
    scheduleCalls++;
    if (!pending.containsKey(request.notifId) && pending.length >= maxPending) {
      throw Exception('Maximum limit of concurrent alarms $maxPending');
    }
    pending[request.notifId] = request;
    if (pending.length > peak) {
      peak = pending.length;
    }
    return true;
  }

  @override
  Future<void> cancel(int notifId) async {
    cancelCalls++;
    pending.remove(notifId);
  }

  @override
  Future<void> cancelAll() async => pending.clear();

  /// Sistem membunyikan dan membuang alarm yang waktunya sudah tiba.
  int fireDue(DateTime now) {
    final List<int> due = <int>[
      for (final MapEntry<int, ReminderRequest> e in pending.entries)
        if (!e.value.fireAt.isAfter(now)) e.key,
    ];
    due.forEach(pending.remove);
    return due.length;
  }

  @override
  Stream<String> get taps => const Stream<String>.empty();

  @override
  Future<String?> takeLaunchPayload() async => null;
}

class _ScaleStore implements ReminderStore {
  final Map<String, StoredReminder> rows = <String, StoredReminder>{};
  int applyCalls = 0;

  @override
  Future<Map<String, StoredReminder>> readAll() async =>
      Map<String, StoredReminder>.of(rows);

  @override
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  }) async {
    applyCalls++;
    deleteKeys.forEach(rows.remove);
    for (final StoredReminder u in upserts) {
      rows[u.key] = u;
    }
  }

  @override
  Future<void> clear() async => rows.clear();
}

String _id(int i) => '00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}';

String _two(int v) => v.toString().padLeft(2, '0');

/// Tanggal `YYYY-MM-DD` mengambang, [days] hari setelah 2026-12-09.
String _dateAfter(int days) {
  final DateTime d = DateTime.utc(2026, 12, 9 + days);
  return '${d.year}-${_two(d.month)}-${_two(d.day)}';
}

/// [count] tugas berjam dengan tenggat tersebar di hari ke-[firstDay] sampai
/// [firstDay] + [spanDays] - 1.
List<ReminderTask> _timedTasks(
  int count, {
  int firstDay = 3,
  int spanDays = 26,
}) {
  return <ReminderTask>[
    for (int i = 0; i < count; i++)
      ReminderTask(
        id: _id(i),
        title: 'Tugas $i',
        dueDate: _dateAfter(firstDay + (i % spanDays)),
        dueTime: '${_two(8 + (i % 10))}:${_two((i * 7) % 60)}',
      ),
  ];
}

List<ReminderTask> _dateOnlyTasks(int count, {int spanDays = 28}) {
  return <ReminderTask>[
    for (int i = 0; i < count; i++)
      ReminderTask(
        id: _id(i),
        title: 'Tugas $i',
        dueDate: _dateAfter(2 + (i % spanDays)),
      ),
  ];
}

class _Env {
  _Env({this.maxPending = 500}) {
    platform = _ScalePlatform(maxPending: maxPending);
    scheduler = newScheduler();
  }

  final int maxPending;
  final DateTime start = DateTime(2026, 12, 9, 10);
  late DateTime now = start;
  late final _ScalePlatform platform;
  final _ScaleStore store = _ScaleStore();
  List<ReminderTask> tasks = <ReminderTask>[];
  String offsets = _defaultOffsets;
  late ReminderScheduler scheduler;

  /// Proses baru (aplikasi dibuka ulang): penjadwal baru, platform dan
  /// catatan tetap.
  ReminderScheduler newScheduler() => ReminderScheduler(
    platform: platform,
    store: store,
    loadInput: () async => ReminderPlanInput(
      tasks: List<ReminderTask>.of(tasks),
      reminderOffsets: offsets,
      hideTitleOnLockscreen: false,
    ),
    clock: () => now,
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 9, 10);

  group('ReminderPlanner pada skala besar', () {
    test('150 tugas berjam (450 calon) dipotong tepat 200 yang terdekat', () {
      final List<ReminderTask> tasks = _timedTasks(150);
      final List<PlannedReminder> all = ReminderPlanner.build(
        tasks: tasks,
        reminderOffsets: _defaultOffsets,
        now: now,
        maxReminders: 100000,
      );
      final List<PlannedReminder> capped = ReminderPlanner.build(
        tasks: tasks,
        reminderOffsets: _defaultOffsets,
        now: now,
      );
      expect(all, hasLength(450));
      expect(capped, hasLength(200));
      expect(
        capped.map((r) => r.key).toList(),
        equals(all.take(200).map((r) => r.key).toList()),
      );
      expect(capped.map((r) => r.key).toSet(), hasLength(200));
    });

    test(
      'pemotongan murni menurut waktu: yang tersisa mendahului yang dibuang',
      () {
        final List<ReminderTask> tasks = _timedTasks(150);
        final List<PlannedReminder> all = ReminderPlanner.build(
          tasks: tasks,
          reminderOffsets: _defaultOffsets,
          now: now,
          maxReminders: 100000,
        );
        final DateTime lastKept = all[199].fireAt;
        final DateTime firstDropped = all[200].fireAt;
        expect(firstDropped.isBefore(lastKept), isFalse);
      },
    );

    test(
      'pemotongan dapat memisahkan pengingat satu tugas (perilaku tercatat)',
      () {
        final List<ReminderTask> tasks = _timedTasks(150);
        final List<PlannedReminder> all = ReminderPlanner.build(
          tasks: tasks,
          reminderOffsets: _defaultOffsets,
          now: now,
          maxReminders: 100000,
        );
        final Set<String> kept = all.take(200).map((r) => r.key).toSet();
        final Set<String> dropped = all.skip(200).map((r) => r.key).toSet();
        final Set<String> keptTasks = kept.map((k) => k.split(':')[1]).toSet();
        final Set<String> droppedTasks = dropped
            .map((k) => k.split(':')[1])
            .toSet();
        // Ada tugas yang sebagian pengingatnya terjadwal dan sebagian belum.
        expect(keptTasks.intersection(droppedTasks).isNotEmpty, isTrue);
      },
    );

    test('150 tugas hanya bertanggal (2 pengingat per tugas) dipotong 200', () {
      final List<PlannedReminder> capped = ReminderPlanner.build(
        tasks: _dateOnlyTasks(150),
        reminderOffsets: _defaultOffsets,
        now: now,
      );
      expect(capped, hasLength(200));
    });

    test(
      '10 selisih (batas server) pada 30 tugas berjam: 300 calon jadi 200',
      () {
        final List<PlannedReminder> capped = ReminderPlanner.build(
          tasks: _timedTasks(30, firstDay: 8, spanDays: 20),
          reminderOffsets: '4320,2880,1440,720,360,180,120,60,30,0',
          now: now,
        );
        expect(capped, hasLength(200));
      },
    );

    test('di bawah batas, semua pengingat ikut: 60 tugas berjam = 180', () {
      final List<PlannedReminder> out = ReminderPlanner.build(
        tasks: _timedTasks(60),
        reminderOffsets: _defaultOffsets,
        now: now,
      );
      expect(out, hasLength(180));
    });

    test('batas jendela 30 hari: tepat di batas ikut, semenit lewat tidak', () {
      // now = 2026-12-09 10:00 -> batas 2027-01-08 10:00.
      final List<PlannedReminder> out = ReminderPlanner.build(
        tasks: const <ReminderTask>[
          ReminderTask(
            id: 'a',
            title: 'Tepat',
            dueDate: '2027-01-09',
            dueTime: '10:00',
          ),
          ReminderTask(
            id: 'b',
            title: 'Lewat',
            dueDate: '2027-01-09',
            dueTime: '10:01',
          ),
        ],
        reminderOffsets: '1440',
        now: now,
      );
      expect(out, hasLength(1));
      expect(out.first.taskId, equals('a'));
    });

    test('tugas bertenggat di luar jendela belum dijadwalkan sama sekali', () {
      final List<PlannedReminder> out = ReminderPlanner.build(
        tasks: _timedTasks(100, firstDay: 40, spanDays: 20),
        reminderOffsets: _defaultOffsets,
        now: now,
      );
      expect(out, isEmpty);
    });

    test('10.000 tugas tetap menghasilkan 200 dan selesai cepat', () {
      final Stopwatch watch = Stopwatch()..start();
      final List<PlannedReminder> out = ReminderPlanner.build(
        tasks: _timedTasks(10000),
        reminderOffsets: _defaultOffsets,
        now: now,
      );
      watch.stop();
      expect(out, hasLength(200));
      // Batas longgar agar tidak rapuh di mesin lambat atau saat suite penuh
      // berjalan paralel (pernah 5406 dan 5629 ms); tujuannya hanya menangkap
      // algoritma yang melonjak, bukan mengukur kecepatan.
      expect(watch.elapsedMilliseconds, lessThan(20000));
    });
  });

  group('ReminderScheduler pada skala besar', () {
    test(
      'putaran pertama: 200 alarm, 200 catatan, ID unik, puncak 200',
      () async {
        final _Env e = _Env()..tasks = _timedTasks(150);
        await e.scheduler.replan();
        expect(e.platform.pending, hasLength(200));
        expect(e.store.rows, hasLength(200));
        expect(e.platform.scheduleCalls, equals(200));
        expect(e.platform.peak, equals(200));
        expect(
          e.store.rows.values.map((r) => r.notifId).toSet(),
          hasLength(200),
        );
        expect(
          e.store.rows.values.every(
            (r) => r.notifId >= 0 && r.notifId <= 0x7FFFFFFF,
          ),
          isTrue,
        );
      },
    );

    test('putaran kedua tanpa perubahan: nol panggilan ke sistem', () async {
      final _Env e = _Env()..tasks = _timedTasks(150);
      await e.scheduler.replan();
      final int scheduled = e.platform.scheduleCalls;
      final int applies = e.store.applyCalls;
      await e.scheduler.replan();
      expect(e.platform.scheduleCalls, equals(scheduled));
      expect(e.platform.cancelCalls, equals(0));
      expect(e.store.applyCalls, equals(applies));
    });

    test(
      'aplikasi dibuka ulang: 200 panggilan jadwal lagi, jumlah tetap 200',
      () async {
        final _Env e = _Env()..tasks = _timedTasks(150);
        await e.scheduler.replan();
        e.scheduler = e.newScheduler();
        await e.scheduler.replan();
        expect(e.platform.scheduleCalls, equals(400));
        expect(e.platform.pending, hasLength(200));
        expect(e.platform.peak, equals(200));
        expect(e.store.rows, hasLength(200));
      },
    );

    test(
      'jendela bergulir: alarm berbunyi, yang berikutnya masuk, tetap <= 200',
      () async {
        final _Env e = _Env()..tasks = _timedTasks(150);
        await e.scheduler.replan();
        for (int day = 1; day <= 10; day++) {
          e.now = e.start.add(Duration(days: day));
          e.platform.fireDue(e.now);
          await e.scheduler.replan();
          expect(e.platform.pending.length <= 200, isTrue);
          expect(e.store.rows.length <= 200, isTrue);
          expect(
            e.platform.pending.values.every((r) => r.fireAt.isAfter(e.now)),
            isTrue,
          );
          // Catatan dan alarm sistem harus selalu sama.
          expect(
            e.store.rows.values.map((r) => r.notifId).toSet(),
            equals(e.platform.pending.keys.toSet()),
          );
        }
        expect(e.platform.peak <= 200, isTrue);
        // Tidak pernah membatalkan alarm yang sudah berbunyi.
        expect(e.platform.cancelCalls, equals(0));
      },
    );

    test(
      'tugas baru yang lebih dekat menyingkirkan 3 alarm paling akhir',
      () async {
        final _Env e = _Env()..tasks = _timedTasks(150);
        await e.scheduler.replan();
        final Set<int> before = e.platform.pending.keys.toSet();
        e.tasks = <ReminderTask>[
          ...e.tasks,
          ReminderTask(
            id: _id(9999),
            title: 'Mendadak',
            dueDate: _dateAfter(2),
            dueTime: '12:00',
          ),
        ];
        await e.scheduler.replan();
        expect(e.platform.pending, hasLength(200));
        expect(e.platform.cancelCalls, equals(3));
        expect(
          before.difference(e.platform.pending.keys.toSet()),
          hasLength(3),
        );
        expect(e.platform.peak <= 201, isTrue);
      },
    );

    test('menghapus tugas membebaskan tempat bagi pengingat yang tadinya terpotong', () async {
      final _Env e = _Env()..tasks = _timedTasks(150);
      await e.scheduler.replan();
      e.tasks = e.tasks.sublist(1); // tugas pertama dihapus
      await e.scheduler.replan();
      expect(e.platform.pending, hasLength(200));
      expect(
        e.platform.pending.values.every((r) => r.payload != 'task:${_id(0)}'),
        isTrue,
      );
    });

    test('batas alarm sistem tercapai: tidak melempar, hanya yang berhasil tercatat', () async {
      final _Env e = _Env(maxPending: 120)..tasks = _timedTasks(150);
      await e.scheduler.replan();
      expect(e.platform.pending, hasLength(120));
      expect(e.store.rows, hasLength(120));
      // Putaran berikutnya mencoba lagi sisanya (80 gagal lagi), tanpa galat.
      final int before = e.platform.scheduleCalls;
      await e.scheduler.replan();
      expect(e.platform.scheduleCalls - before, equals(80));
      expect(e.platform.pending, hasLength(120));
    });

    test(
      '200 pengingat jauh di bawah batas 500 alarm per aplikasi Android',
      () async {
        final _Env e = _Env()..tasks = _timedTasks(500);
        await e.scheduler.replan();
        expect(e.platform.peak, equals(200));
      },
    );
  });
}
