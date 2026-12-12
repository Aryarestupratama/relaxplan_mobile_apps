import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late SettingsRepository repository;
  late SettingsActions actions;
  final DateTime now = DateTime.utc(2026, 12, 10, 9);

  setUp(() {
    int counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    repository = SettingsRepository(db, outbox, clock: () => now);
    actions = SettingsActions(repository);
  });
  tearDown(() => db.close());

  Future<Map<String, Object?>> lastPayload() async {
    final OutboxEntry entry = (await outbox.pending()).last;
    expect(entry.entity, 'settings');
    return jsonDecode(entry.payloadJson) as Map<String, Object?>;
  }

  test('selisih pengingat tersimpan dan masuk antrean', () async {
    expect(await actions.setReminderOffsets(<int>{60, 1440}), isTrue);

    expect((await repository.read()).reminderOffsets, '1440,60');
    expect((await lastPayload())['reminder_offsets'], '1440,60');
  });

  test('semua pengingat dimatikan menjadi teks kosong', () async {
    expect(await actions.setReminderOffsets(<int>{}), isTrue);

    expect((await repository.read()).reminderOffsets, '');
    expect((await lastPayload())['reminder_offsets'], '');
  });

  test('sembunyikan judul di layar kunci', () async {
    expect(await actions.setHideTitleOnLockscreen(hide: true), isTrue);

    expect((await repository.read()).hideTitleOnLockscreen, isTrue);
    expect((await lastPayload())['hide_title_on_lockscreen'], true);
  });

  test('jam awal hari 0 sampai 6 diterima', () async {
    expect(await actions.setDayStartHour(2), isTrue);

    expect((await repository.read()).dayStartHour, 2);
    expect((await lastPayload())['day_start_hour'], 2);
  });

  test(
    'jam awal hari di luar 0 sampai 6 ditolak tanpa mengubah apa pun',
    () async {
      expect(await actions.setDayStartHour(7), isFalse);
      expect(await actions.setDayStartHour(-1), isFalse);

      expect((await repository.read()).dayStartHour, 4);
      expect(await outbox.pending(), isEmpty);
    },
  );

  test('Pomodoro tersimpan dan masuk antrean', () async {
    const PomodoroValues values = PomodoroValues(
      focusMinutes: 50,
      shortBreakMinutes: 10,
      longBreakMinutes: 30,
      cycles: 3,
    );
    expect(await actions.setPomodoro(values), isTrue);

    final SettingsRow row = await repository.read();
    expect(row.pomodoroFocusMinutes, 50);
    expect(row.pomodoroShortBreakMinutes, 10);
    expect(row.pomodoroLongBreakMinutes, 30);
    expect(row.pomodoroCycles, 3);
    final Map<String, Object?> payload = await lastPayload();
    expect(payload['pomodoro_focus_minutes'], 50);
    expect(payload['pomodoro_short_break_minutes'], 10);
    expect(payload['pomodoro_long_break_minutes'], 30);
    expect(payload['pomodoro_cycles'], 3);
  });

  test('Pomodoro di luar batas server ditolak tanpa menulis', () async {
    const PomodoroValues tooShort = PomodoroValues(
      focusMinutes: 4,
      shortBreakMinutes: 5,
      longBreakMinutes: 15,
      cycles: 4,
    );
    const PomodoroValues tooManyCycles = PomodoroValues(
      focusMinutes: 25,
      shortBreakMinutes: 5,
      longBreakMinutes: 15,
      cycles: 9,
    );
    expect(await actions.setPomodoro(tooShort), isFalse);
    expect(await actions.setPomodoro(tooManyCycles), isFalse);

    expect((await repository.read()).pomodoroFocusMinutes, 25);
    expect(await outbox.pending(), isEmpty);
  });

  test('kegagalan repository menjadi false tanpa melempar', () async {
    final SettingsActions failing = SettingsActions(_ThrowingRepository());

    expect(await failing.setHideTitleOnLockscreen(hide: true), isFalse);
    expect(await failing.setDayStartHour(2), isFalse);
    expect(await failing.setReminderOffsets(<int>{0}), isFalse);
  });
}

/// Repository yang selalu gagal menulis.
class _ThrowingRepository implements SettingsRepository {
  @override
  Future<void> update(SettingsChanges changes) {
    throw StateError('gagal');
  }

  @override
  Stream<SettingsRow> watch() => const Stream<SettingsRow>.empty();

  @override
  Future<SettingsRow> read() => throw StateError('gagal');
}
