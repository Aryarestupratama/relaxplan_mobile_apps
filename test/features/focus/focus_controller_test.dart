import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/focus_alarm_platform.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_active_store.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

class _MemoryStore implements FocusActiveStore {
  ActiveFocus? value;
  int clears = 0;

  @override
  ActiveFocus? read() => value;

  @override
  Future<void> write(ActiveFocus session) async => value = session;

  @override
  Future<void> clear() async {
    clears++;
    value = null;
  }
}

class _Scheduled {
  const _Scheduled(this.endsAt, this.title, this.body, this.payload);

  final DateTime endsAt;
  final String title;
  final String body;
  final String payload;
}

class _FakeAlarm implements FocusAlarmPlatform {
  final List<_Scheduled> scheduled = <_Scheduled>[];
  int cancels = 0;
  bool failSchedule = false;

  @override
  Future<bool> scheduleEnd({
    required DateTime endsAt,
    required String title,
    required String body,
    required String payload,
  }) async {
    if (failSchedule) {
      throw Exception('gagal');
    }
    scheduled.add(_Scheduled(endsAt, title, body, payload));
    return true;
  }

  @override
  Future<void> cancelEnd() async => cancels++;
}

class _Setup {
  _Setup() {
    db = AppDatabase(NativeDatabase.memory());
    int counter = 0;
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        idGeneratorProvider.overrideWithValue(() => 'id-${++counter}'),
        focusActiveStoreProvider.overrideWithValue(store),
        focusAlarmPlatformProvider.overrideWithValue(alarm),
      ],
    );
    // Menjaga provider autoDispose tetap hidup selama tes.
    final ProviderSubscription<FocusState> subscription = container.listen(
      focusControllerProvider,
      (previous, next) {},
    );
    addTearDown(() async {
      subscription.close();
      container.dispose();
      await db.close();
    });
  }

  final DateTime t0 = DateTime.utc(2026, 12, 12, 10);
  late DateTime now = t0;
  final _MemoryStore store = _MemoryStore();
  final _FakeAlarm alarm = _FakeAlarm();
  late final AppDatabase db;
  late final ProviderContainer container;

  FocusController get controller =>
      container.read(focusControllerProvider.notifier);

  FocusState get state => container.read(focusControllerProvider);

  Future<List<FocusSession>> sessions() => db.select(db.focusSessions).get();

  void advance(Duration by) => now = now.add(by);
}

void main() {
  test(
    'mulai: menyimpan sesi, menjadwalkan notifikasi akhir, berjalan',
    () async {
      final _Setup s = _Setup();
      expect(s.state, isA<FocusIdle>());

      expect(await s.controller.start(), isTrue);

      final FocusState state = s.state;
      expect(state, isA<FocusRunning>());
      final ActiveFocus session = (state as FocusRunning).session;
      expect(session.startedAt, s.t0);
      expect(session.plannedSeconds, 1500);
      expect(s.store.value, same(session));
      expect(s.alarm.scheduled, hasLength(1));
      expect(
        s.alarm.scheduled.single.endsAt,
        DateTime.utc(2026, 12, 12, 10, 25),
      );
      expect(s.alarm.scheduled.single.payload, ReminderPayload.focus);
      // Teks notifikasi tetap, tanpa judul tugas (RULE-P045).
      expect(s.alarm.scheduled.single.title, AppTexts.focusNotificationTitle);
      expect(s.alarm.scheduled.single.body, AppTexts.focusNotificationBody(5));
      expect(await s.sessions(), isEmpty);
    },
  );

  test('lama sesi mengikuti pengaturan Pomodoro', () async {
    final _Setup s = _Setup();
    await (s.db.update(
      s.db.userSettings,
    )).write(const UserSettingsCompanion(pomodoroFocusMinutes: Value<int>(40)));
    await s.controller.start();
    expect((s.state as FocusRunning).session.plannedSeconds, 2400);
  });

  test('mulai dengan tambahan menit hanya memperpanjang sesi ini', () async {
    final _Setup s = _Setup();
    expect(await s.controller.start(extraMinutes: 10), isTrue);
    expect((s.state as FocusRunning).session.plannedSeconds, 2100);
    expect(s.alarm.scheduled.single.endsAt, DateTime.utc(2026, 12, 12, 10, 35));
  });

  test('tambahan menit dibatasi dan tidak boleh negatif', () async {
    final _Setup s = _Setup();
    expect(await s.controller.start(extraMinutes: 500), isTrue);
    // 25 menit + batas tambahan 60 menit.
    expect((s.state as FocusRunning).session.plannedSeconds, 5100);

    final _Setup t = _Setup();
    expect(await t.controller.start(extraMinutes: -5), isTrue);
    expect((t.state as FocusRunning).session.plannedSeconds, 1500);
  });

  test('istirahat singkat dari siap mulai: lama dan siklus', () async {
    final _Setup s = _Setup();
    final String taskId = await s.container
        .read(taskRepositoryProvider)
        .create(const TaskDraft(title: 'Belajar'));
    expect(
      await s.controller.start(kind: FocusKind.shortBreak, taskId: taskId),
      isTrue,
    );
    final ActiveFocus session = (s.state as FocusRunning).session;
    expect(session.kind, FocusKind.shortBreak);
    expect(session.plannedSeconds, 300);
    expect(session.cycle, 1);
    // Istirahat tidak terikat ke tugas.
    expect(session.taskId, isNull);
  });

  test('istirahat panjang dari siap mulai dianggap akhir siklus', () async {
    final _Setup s = _Setup();
    expect(await s.controller.start(kind: FocusKind.longBreak), isTrue);
    final ActiveFocus session = (s.state as FocusRunning).session;
    expect(session.kind, FocusKind.longBreak);
    expect(session.plannedSeconds, 900);
    expect(session.cycle, session.cycles);
  });

  test('mulai saat sudah ada sesi berjalan ditolak', () async {
    final _Setup s = _Setup();
    await s.controller.start();
    expect(await s.controller.start(), isFalse);
    expect(s.alarm.scheduled, hasLength(1));
  });

  test('gagal menjadwalkan notifikasi tidak menggagalkan sesi', () async {
    final _Setup s = _Setup();
    s.alarm.failSchedule = true;
    expect(await s.controller.start(), isTrue);
    expect(s.state, isA<FocusRunning>());
  });

  test(
    'dihentikan lebih awal: mencatat waktu berjalan, bukan selesai',
    () async {
      final _Setup s = _Setup();
      final String taskId = await s.container
          .read(taskRepositoryProvider)
          .create(const TaskDraft(title: 'Belajar'));
      await s.controller.start(taskId: taskId);
      s.advance(const Duration(minutes: 10));

      expect(await s.controller.stop(), isTrue);

      final FocusState state = s.state;
      expect(state, isA<FocusSummary>());
      final FocusResult result = (state as FocusSummary).result;
      expect(result.completed, isFalse);
      expect(result.actualSeconds, 600);
      expect(result.plannedSeconds, 1500);
      expect(result.taskId, taskId);

      final FocusSession row = (await s.sessions()).single;
      expect(row.kind, 'focus');
      expect(row.completed, isFalse);
      expect(row.actualSeconds, 600);
      expect(row.plannedSeconds, 1500);
      expect(row.taskId, taskId);
      expect(row.startedAt, '2026-12-12T10:00:00.000Z');
      expect(row.endedAt, '2026-12-12T10:10:00.000Z');

      expect(s.store.value, isNull);
      expect(s.alarm.cancels, 1);

      // Satu mutasi focus_session masuk antrean (RULE-P034).
      final entries = (await s.container.read(outboxProvider).pending())
          .where((e) => e.entity == 'focus_session')
          .toList();
      expect(entries, hasLength(1));
      final Map<String, Object?> payload =
          jsonDecode(entries.single.payloadJson) as Map<String, Object?>;
      expect(payload['completed'], isFalse);
      expect(payload['actual_seconds'], 600);
    },
  );

  test('completeIfDue sebelum waktunya tidak berbuat apa pun', () async {
    final _Setup s = _Setup();
    await s.controller.start();
    s.advance(const Duration(minutes: 24));

    expect(await s.controller.completeIfDue(), isFalse);
    expect(s.state, isA<FocusRunning>());
    expect(await s.sessions(), isEmpty);
  });

  test(
    'completeIfDue setelah habis: selesai, berakhir tepat di waktunya',
    () async {
      final _Setup s = _Setup();
      await s.controller.start();
      // Aplikasi baru dibuka 2 jam kemudian.
      s.advance(const Duration(hours: 2));

      expect(await s.controller.completeIfDue(), isTrue);

      final FocusResult result = (s.state as FocusSummary).result;
      expect(result.completed, isTrue);
      expect(result.actualSeconds, 1500);
      final FocusSession row = (await s.sessions()).single;
      expect(row.completed, isTrue);
      expect(row.actualSeconds, 1500);
      expect(row.endedAt, '2026-12-12T10:25:00.000Z');
      expect(s.store.value, isNull);
      expect(s.alarm.cancels, 1);
    },
  );

  test('stop yang jatuh setelah waktu habis tetap dicatat selesai', () async {
    final _Setup s = _Setup();
    await s.controller.start();
    s.advance(const Duration(minutes: 26));

    await s.controller.stop();

    expect((s.state as FocusSummary).result.completed, isTrue);
    expect((await s.sessions()).single.actualSeconds, 1500);
  });

  test('sesi tersimpan dipulihkan saat controller dibangun ulang', () async {
    final _Setup s = _Setup();
    s.store.value = ActiveFocus(
      startedAt: s.t0.subtract(const Duration(minutes: 30)),
      plannedSeconds: 1500,
    );
    // Controller dibuang lalu dibangun ulang (mis. proses dimulai ulang).
    s.container.invalidate(focusControllerProvider);

    final FocusState state = s.state;
    expect(state, isA<FocusRunning>());
    expect((state as FocusRunning).session.isDue(s.now), isTrue);

    await s.controller.completeIfDue();
    expect((s.state as FocusSummary).result.completed, isTrue);
  });

  test('tugas yang sudah dihapus tidak diikat ke catatan', () async {
    final _Setup s = _Setup();
    final String taskId = await s.container
        .read(taskRepositoryProvider)
        .create(const TaskDraft(title: 'Sementara'));
    await s.controller.start(taskId: taskId);
    await s.container.read(taskRepositoryProvider).delete(taskId);
    s.advance(const Duration(minutes: 5));

    await s.controller.stop();

    expect((await s.sessions()).single.taskId, isNull);
  });

  test('dismissSummary kembali ke siap mulai', () async {
    final _Setup s = _Setup();
    await s.controller.start();
    await s.controller.stop();
    expect(s.state, isA<FocusSummary>());

    s.controller.dismissSummary();

    expect(s.state, isA<FocusIdle>());
    expect(await s.controller.start(), isTrue);
  });

  test('stop tanpa sesi berjalan tidak berbuat apa pun', () async {
    final _Setup s = _Setup();
    expect(await s.controller.stop(), isFalse);
    expect(s.state, isA<FocusIdle>());
    expect(await s.sessions(), isEmpty);
  });

  Future<void> setPomodoro(
    _Setup s, {
    int shortMinutes = 5,
    int longMinutes = 15,
    int cycles = 4,
  }) async {
    await s.db
        .update(s.db.userSettings)
        .write(
          UserSettingsCompanion(
            pomodoroShortBreakMinutes: Value<int>(shortMinutes),
            pomodoroLongBreakMinutes: Value<int>(longMinutes),
            pomodoroCycles: Value<int>(cycles),
          ),
        );
  }

  test(
    'istirahat singkat setelah fokus: lama dari pengaturan, tugas terbawa',
    () async {
      final _Setup s = _Setup();
      await setPomodoro(s, shortMinutes: 7);
      await s.controller.start(taskId: 'ghost');
      s.advance(const Duration(minutes: 25));
      await s.controller.completeIfDue();

      expect(await s.controller.startBreak(), isTrue);

      final ActiveFocus session = (s.state as FocusRunning).session;
      expect(session.kind, FocusKind.shortBreak);
      expect(session.plannedSeconds, 420);
      expect(session.cycle, 1);
      expect(session.taskId, 'ghost');
      expect(s.store.value, same(session));
      expect(
        s.alarm.scheduled.last.title,
        AppTexts.focusBreakNotificationTitle,
      );
      expect(s.alarm.scheduled.last.payload, ReminderPayload.focus);
    },
  );

  test('sesi fokus terakhir siklus diikuti istirahat panjang', () async {
    final _Setup s = _Setup();
    await setPomodoro(s, longMinutes: 20, cycles: 2);
    await s.controller.start();
    s.advance(const Duration(minutes: 25));
    await s.controller.completeIfDue();
    await s.controller.startBreak(); // singkat (fokus 1 dari 2)
    expect((s.state as FocusRunning).session.kind, FocusKind.shortBreak);
    s.advance(const Duration(minutes: 5));
    await s.controller.completeIfDue();

    expect(await s.controller.continueFocus(), isTrue); // fokus 2
    final ActiveFocus second = (s.state as FocusRunning).session;
    expect(second.kind, FocusKind.focus);
    expect(second.cycle, 2);
    s.advance(const Duration(minutes: 25));
    await s.controller.completeIfDue();
    await s.controller.startBreak();

    final ActiveFocus longBreak = (s.state as FocusRunning).session;
    expect(longBreak.kind, FocusKind.longBreak);
    expect(longBreak.plannedSeconds, 1200);

    // Setelah istirahat panjang urutan kembali ke 1.
    s.advance(const Duration(minutes: 20));
    await s.controller.completeIfDue();
    await s.controller.continueFocus();
    expect((s.state as FocusRunning).session.cycle, 1);
  });

  test(
    'istirahat dicatat sebagai sesi tanpa tugas dan tertandai selesai',
    () async {
      final _Setup s = _Setup();
      final String taskId = await s.container
          .read(taskRepositoryProvider)
          .create(const TaskDraft(title: 'Belajar'));
      await s.controller.start(taskId: taskId);
      s.advance(const Duration(minutes: 25));
      await s.controller.completeIfDue();
      await s.controller.startBreak();
      s.advance(
        const Duration(minutes: 40),
      ); // aplikasi baru dibuka lama kemudian

      expect(await s.controller.completeIfDue(), isTrue);

      final FocusResult result = (s.state as FocusSummary).result;
      expect(result.isBreak, isTrue);
      expect(result.completed, isTrue);
      expect(result.actualSeconds, 300);
      final List<FocusSession> rows = await s.sessions();
      final FocusSession breakRow = rows.firstWhere(
        (r) => r.kind == 'short_break',
      );
      expect(breakRow.taskId, isNull);
      expect(breakRow.completed, isTrue);
      expect(breakRow.actualSeconds, 300);
      expect(breakRow.endedAt, '2026-12-12T10:30:00.000Z');
    },
  );

  test(
    'Lanjut fokus saat istirahat berjalan: mencatat istirahat lalu mulai fokus',
    () async {
      final _Setup s = _Setup();
      final String taskId = await s.container
          .read(taskRepositoryProvider)
          .create(const TaskDraft(title: 'Belajar'));
      await s.controller.start(taskId: taskId);
      s.advance(const Duration(minutes: 25));
      await s.controller.completeIfDue();
      await s.controller.startBreak();
      s.advance(const Duration(minutes: 2));

      expect(await s.controller.continueFocus(), isTrue);

      final ActiveFocus next = (s.state as FocusRunning).session;
      expect(next.kind, FocusKind.focus);
      expect(next.cycle, 2);
      expect(next.taskId, taskId);
      final FocusSession breakRow = (await s.sessions()).firstWhere(
        (r) => r.kind == 'short_break',
      );
      expect(breakRow.completed, isFalse);
      expect(breakRow.actualSeconds, 120);
    },
  );

  test(
    'Perpanjang 5 menit: menambah waktu dan menjadwalkan ulang notifikasi',
    () async {
      final _Setup s = _Setup();
      await s.controller.start();
      s.advance(const Duration(minutes: 25));
      await s.controller.completeIfDue();
      await s.controller.startBreak();
      final DateTime firstEnd = (s.state as FocusRunning).session.endsAt;
      s.advance(const Duration(minutes: 1));

      expect(await s.controller.extendBreak(), isTrue);

      final ActiveFocus session = (s.state as FocusRunning).session;
      expect(session.plannedSeconds, 600);
      expect(session.endsAt, firstEnd.add(const Duration(minutes: 5)));
      expect(s.store.value, same(session));
      expect(s.alarm.scheduled.last.endsAt, session.endsAt);
    },
  );

  test(
    'Perpanjang ditolak untuk sesi fokus dan istirahat yang sudah habis',
    () async {
      final _Setup s = _Setup();
      await s.controller.start();
      expect(await s.controller.extendBreak(), isFalse);

      s.advance(const Duration(minutes: 25));
      await s.controller.completeIfDue();
      await s.controller.startBreak();
      s.advance(const Duration(minutes: 6));
      expect(await s.controller.extendBreak(), isFalse);
    },
  );

  test('startBreak hanya dari ringkasan sesi fokus', () async {
    final _Setup s = _Setup();
    expect(await s.controller.startBreak(), isFalse);
    await s.controller.start();
    expect(await s.controller.startBreak(), isFalse);
  });

  test(
    'Mulai sesi lagi dari ringkasan fokus melanjutkan urutan siklus',
    () async {
      final _Setup s = _Setup();
      await s.controller.start();
      await s.controller.stop();

      expect(await s.controller.continueFocus(), isTrue);

      expect((s.state as FocusRunning).session.cycle, 2);
    },
  );
}
