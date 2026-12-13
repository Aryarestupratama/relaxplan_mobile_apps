import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_hash.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/sleep_reminder_planner.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

class _FakePlatform implements ReminderPlatform {
  bool exact = false;
  String tz = 'Asia/Jakarta';
  bool failSchedule = false;
  bool returnFalse = false;
  int initCalls = 0;
  final List<ReminderRequest> scheduled = [];
  final List<int> cancelled = [];
  int cancelAllCalls = 0;
  Completer<void>? gate;
  @override
  Future<void> initialize() async => initCalls++;
  @override
  Future<ReminderCapabilities> capabilities() async =>
      ReminderCapabilities(exactAlarmsAllowed: exact, timezoneId: tz);
  @override
  Future<bool> schedule(ReminderRequest request) async {
    if (gate != null) await gate!.future;
    if (failSchedule) throw Exception('boom');
    if (returnFalse) return false;
    scheduled.add(request);
    return true;
  }

  @override
  Future<void> cancel(int notifId) async => cancelled.add(notifId);
  @override
  Future<void> cancelAll() async => cancelAllCalls++;
  @override
  Stream<String> get taps => const Stream.empty();
  @override
  Future<String?> takeLaunchPayload() async => null;
}

class _FakeStore implements ReminderStore {
  final Map<String, StoredReminder> rows = {};
  int applyCalls = 0;
  @override
  Future<Map<String, StoredReminder>> readAll() async => Map.of(rows);
  @override
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  }) async {
    applyCalls++;
    for (final k in deleteKeys) {
      rows.remove(k);
    }
    for (final u in upserts) {
      // emulate UNIQUE(notif_id)
      for (final r in rows.values) {
        if (r.notifId == u.notifId && r.key != u.key) {
          throw StateError('unique notif_id');
        }
      }
      rows[u.key] = u;
    }
  }

  @override
  Future<void> clear() async => rows.clear();
}

ReminderTask _t(
  String id,
  String date, [
  String? time,
  String title = 'Judul',
]) => ReminderTask(id: id, title: title, dueDate: date, dueTime: time);

class _Env {
  _Env() {
    scheduler = ReminderScheduler(
      platform: platform,
      store: store,
      loadInput: () async {
        loads++;
        return ReminderPlanInput(
          tasks: List<ReminderTask>.of(tasks),
          reminderOffsets: offsets,
          hideTitleOnLockscreen: hide,
          sleep: sleep,
        );
      },
      clock: () => now,
    );
  }

  DateTime now = DateTime(2026, 12, 9, 10);
  final _FakePlatform platform = _FakePlatform();
  final _FakeStore store = _FakeStore();
  List<ReminderTask> tasks = <ReminderTask>[
    _t('a', '2026-12-11', '16:00'),
    _t('b', '2026-12-12'),
  ];
  String offsets = '1440,60,0';
  bool hide = false;
  SleepPlan? sleep;
  int loads = 0;
  late final ReminderScheduler scheduler;
}

void main() {
  test('putaran pertama menjadwalkan semua dan mencatatnya', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    expect(e.platform.scheduled, hasLength(5));
    expect(e.store.rows, hasLength(5));
    expect(e.store.rows.values.map((r) => r.notifId).toSet(), hasLength(5));
    expect(e.store.rows.values.every((r) => !r.fireAt.endsWith('Z')), isTrue);
    // Judul tugas tidak disalin ke catatan (RULE-P031).
    expect(
      e.store.rows.values.every((r) => !r.signature.contains('Judul')),
      isTrue,
    );
  });

  test('tanpa perubahan: tidak menjadwal, membatalkan, atau menulis', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    e.platform.scheduled.clear();
    final int applies = e.store.applyCalls;
    await e.scheduler.replan();
    expect(e.platform.scheduled, isEmpty);
    expect(e.platform.cancelled, isEmpty);
    expect(e.store.applyCalls, applies);
  });

  test('judul berubah: hanya tugas itu dijadwalkan ulang, ID sama', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    final Set<int> ids = e.store.rows.values.map((r) => r.notifId).toSet();
    e.platform.scheduled.clear();
    e.tasks = <ReminderTask>[
      _t('a', '2026-12-11', '16:00', 'Judul baru'),
      _t('b', '2026-12-12'),
    ];
    await e.scheduler.replan();
    expect(e.platform.scheduled, hasLength(3));
    expect(e.platform.scheduled.every((r) => r.payload == 'task:a'), isTrue);
    expect(e.platform.scheduled.every((r) => ids.contains(r.notifId)), isTrue);
    expect(e.platform.scheduled.every((r) => r.title == 'Judul baru'), isTrue);
  });

  test(
    'tenggat dipindah: dijadwalkan ulang dengan ID kunci yang sama',
    () async {
      final _Env e = _Env();
      await e.scheduler.replan();
      final int id = e.store.rows['task:a:offset:60']!.notifId;
      e.tasks = <ReminderTask>[
        _t('a', '2026-12-13', '16:00'),
        _t('b', '2026-12-12'),
      ];
      e.platform.scheduled.clear();
      await e.scheduler.replan();
      expect(e.platform.scheduled, hasLength(3));
      expect(e.store.rows['task:a:offset:60']!.notifId, id);
    },
  );

  test('tugas selesai atau dihapus: alarm menunggu dibatalkan', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    e.tasks = <ReminderTask>[_t('b', '2026-12-12')];
    await e.scheduler.replan();
    expect(e.platform.cancelled, hasLength(3));
    expect(e.store.rows.keys.every((k) => k.startsWith('task:b')), isTrue);
  });

  test(
    'pengingat yang sudah berbunyi dihapus dari catatan tanpa membatalkan',
    () async {
      final _Env e = _Env();
      await e.scheduler.replan();
      e.platform.cancelled.clear();
      e.now = DateTime(2026, 12, 12, 9, 30);
      e.tasks = <ReminderTask>[];
      await e.scheduler.replan();
      expect(e.platform.cancelled, isEmpty);
      expect(e.store.rows, isEmpty);
    },
  );

  test(
    'izin alarm tepat berubah: semua dijadwalkan ulang sesuai mode',
    () async {
      final _Env e = _Env();
      await e.scheduler.replan();
      e.platform.scheduled.clear();
      e.platform.exact = true;
      await e.scheduler.replan();
      expect(e.platform.scheduled, hasLength(5));
      expect(e.platform.scheduled.every((r) => r.exact), isTrue);
      e.platform.scheduled.clear();
      e.platform.exact = false;
      await e.scheduler.replan();
      expect(e.platform.scheduled, hasLength(5));
      expect(e.platform.scheduled.every((r) => !r.exact), isTrue);
    },
  );

  test('sembunyikan judul di layar kunci berubah: dijadwalkan ulang', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    e.platform.scheduled.clear();
    e.hide = true;
    await e.scheduler.replan();
    expect(e.platform.scheduled, hasLength(5));
    expect(e.platform.scheduled.every((r) => r.hideOnLockscreen), isTrue);
    expect(
      e.platform.scheduled.every(
        (r) => r.title == AppTexts.reminderTitleHidden,
      ),
      isTrue,
    );
    expect(e.platform.scheduled.any((r) => r.title == 'Judul'), isFalse);

    // Dimatikan lagi: judul tugas kembali.
    e.platform.scheduled.clear();
    e.hide = false;
    await e.scheduler.replan();
    expect(e.platform.scheduled, hasLength(5));
    expect(e.platform.scheduled.every((r) => r.title == 'Judul'), isTrue);
    expect(e.platform.scheduled.every((r) => !r.hideOnLockscreen), isTrue);
  });

  test(
    'zona waktu berubah, force, dan proses baru menyegarkan semuanya',
    () async {
      final _Env e = _Env();
      await e.scheduler.replan();
      e.platform.scheduled.clear();
      e.platform.tz = 'Asia/Makassar';
      await e.scheduler.replan();
      expect(e.platform.scheduled, hasLength(5));
      e.platform.scheduled.clear();
      await e.scheduler.replan();
      expect(e.platform.scheduled, isEmpty);
      await e.scheduler.replan(force: true);
      expect(e.platform.scheduled, hasLength(5));

      e.platform.scheduled.clear();
      final ReminderScheduler cold = ReminderScheduler(
        platform: e.platform,
        store: e.store,
        loadInput: () async => ReminderPlanInput(
          tasks: e.tasks,
          reminderOffsets: e.offsets,
          hideTitleOnLockscreen: e.hide,
        ),
        clock: () => e.now,
      );
      await cold.replan();
      expect(e.platform.scheduled, hasLength(5));
      e.platform.scheduled.clear();
      await cold.replan();
      expect(e.platform.scheduled, isEmpty);
    },
  );

  test('cancelAll membatalkan di sistem dan mengosongkan catatan', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    await e.scheduler.cancelAll();
    expect(e.platform.cancelAllCalls, 1);
    expect(e.store.rows, isEmpty);
  });

  test('gagal atau ditolak menjadwal: tidak dicatat dan dicoba lagi', () async {
    final _Env e = _Env();
    e.platform.failSchedule = true;
    await e.scheduler.replan();
    expect(e.store.rows, isEmpty);
    e.platform.failSchedule = false;
    await e.scheduler.replan();
    expect(e.store.rows, hasLength(5));

    final _Env f = _Env();
    f.platform.returnFalse = true;
    await f.scheduler.replan();
    expect(f.store.rows, isEmpty);
  });

  test('tabrakan ID notifikasi diselesaikan dengan ID berikutnya', () async {
    final _Env e = _Env();
    const String key = 'task:a:offset:1440';
    final int id = ReminderHash.notificationId(key);
    e.store.rows['task:zzz:offset:0'] = StoredReminder(
      key: 'task:zzz:offset:0',
      notifId: id,
      fireAt: '2026-12-20T10:00:00.000',
      channel: 'deadline',
      signature: 'x',
    );
    await e.scheduler.replan();
    expect(e.store.rows[key]!.notifId, ReminderHash.nextNotificationId(id));
    expect(e.store.rows.containsKey('task:zzz:offset:0'), isFalse);
    expect(e.platform.cancelled, contains(id));
  });

  test(
    'panggilan bersamaan diserialkan dengan satu putaran lanjutan',
    () async {
      final _Env e = _Env();
      e.platform.gate = Completer<void>();
      final Future<void> first = e.scheduler.replan();
      final Future<void> second = e.scheduler.replan();
      await Future<void>.delayed(Duration.zero);
      e.platform.gate!.complete();
      await Future.wait(<Future<void>>[first, second]);
      expect(e.loads, 2);
      expect(e.store.rows, hasLength(5));
    },
  );

  test(
    'jendela bergulir: maks. 200, tugas selesai menarik pengingat berikutnya',
    () async {
      final _Env e = _Env();
      e.tasks = <ReminderTask>[
        for (int i = 0; i < 100; i++)
          _t(
            'k$i',
            '2026-12-${(10 + i % 15).toString().padLeft(2, '0')}',
            '${(8 + i % 12).toString().padLeft(2, '0')}:00',
          ),
      ];
      await e.scheduler.replan();
      expect(e.store.rows, hasLength(200));
      final Set<String> first = e.store.rows.keys.toSet();
      e.tasks = e.tasks.sublist(1);
      await e.scheduler.replan();
      expect(e.store.rows, hasLength(200));
      expect(e.store.rows.keys.toSet().difference(first), isNotEmpty);
    },
  );

  test('pengaturan selisih dikosongkan: semua dibatalkan', () async {
    final _Env e = _Env();
    await e.scheduler.replan();
    e.offsets = '';
    e.platform.cancelled.clear();
    await e.scheduler.replan();
    expect(e.store.rows, isEmpty);
    expect(e.platform.cancelled, hasLength(5));
  });

  group('pengingat tidur (TASK-P077)', () {
    const SleepPlan both = SleepPlan(
      bedtime: '21:00',
      targetMinutes: 480,
      bedtimeEnabled: true,
      affirmationEnabled: true,
    );
    const SleepPlan bedOnly = SleepPlan(
      bedtime: '21:00',
      targetMinutes: 480,
      bedtimeEnabled: true,
      affirmationEnabled: false,
    );

    test(
      'dijadwalkan pada saluran masing-masing dan tercatat tanpa tugas',
      () async {
        final _Env e = _Env()
          ..tasks = <ReminderTask>[]
          ..sleep = both;
        await e.scheduler.replan();

        expect(e.platform.scheduled, hasLength(28));
        final Set<ReminderChannel> channels = e.platform.scheduled
            .map((r) => r.channel)
            .toSet();
        expect(channels, <ReminderChannel>{
          ReminderChannel.sleep,
          ReminderChannel.sleepAffirmation,
        });
        expect(e.store.rows, hasLength(28));
        expect(e.store.rows.values.every((r) => r.taskId == null), isTrue);
        expect(e.store.rows.values.map((r) => r.channel).toSet(), <String>{
          'sleep',
          'sleep_affirmation',
        });
      },
    );

    test(
      'pesan tengah tidur dimatikan: hanya yang tersisa dibatalkan',
      () async {
        final _Env e = _Env()
          ..tasks = <ReminderTask>[]
          ..sleep = both;
        await e.scheduler.replan();
        e.platform.scheduled.clear();

        e.sleep = bedOnly;
        await e.scheduler.replan();

        expect(e.platform.cancelled, hasLength(14));
        expect(e.platform.scheduled, isEmpty);
        expect(e.store.rows, hasLength(14));
        expect(e.store.rows.values.every((r) => r.channel == 'sleep'), isTrue);
      },
    );

    test(
      'jam tidur berubah: semua pengingat tidur dijadwalkan ulang, ID sama',
      () async {
        final _Env e = _Env()
          ..tasks = <ReminderTask>[]
          ..sleep = bedOnly;
        await e.scheduler.replan();
        final Map<String, int> idsBefore = <String, int>{
          for (final r in e.store.rows.values) r.key: r.notifId,
        };
        e.platform.scheduled.clear();

        e.sleep = const SleepPlan(
          bedtime: '22:00',
          targetMinutes: 480,
          bedtimeEnabled: true,
          affirmationEnabled: false,
        );
        await e.scheduler.replan();

        expect(e.platform.scheduled, hasLength(14));
        for (final r in e.store.rows.values) {
          expect(r.notifId, idsBefore[r.key]);
          expect(r.fireAt.contains('T22:00'), isTrue);
        }
      },
    );

    test('tanpa perubahan: tidak ada penjadwalan ulang', () async {
      final _Env e = _Env()
        ..tasks = <ReminderTask>[]
        ..sleep = both;
      await e.scheduler.replan();
      e.platform.scheduled.clear();

      await e.scheduler.replan();

      expect(e.platform.scheduled, isEmpty);
      expect(e.platform.cancelled, isEmpty);
    });

    test('isi tidak memuat judul tugas dan ikut bersama tugas', () async {
      final _Env e = _Env()..sleep = both;
      await e.scheduler.replan();

      final sleepRequests = e.platform.scheduled
          .where(
            (r) =>
                r.channel == ReminderChannel.sleep ||
                r.channel == ReminderChannel.sleepAffirmation,
          )
          .toList();
      expect(sleepRequests, hasLength(28));
      expect(sleepRequests.every((r) => !r.title.contains('Judul')), isTrue);
      expect(
        e.platform.scheduled.where(
          (r) => r.channel == ReminderChannel.deadline,
        ),
        hasLength(5),
      );
    });
  });
}
