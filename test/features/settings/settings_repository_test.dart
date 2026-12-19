import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late SettingsRepository settings;
  final DateTime now = DateTime.utc(2026, 12, 6, 9);

  setUp(() {
    int counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    settings = SettingsRepository(db, outbox, clock: () => now);
  });
  tearDown(() => db.close());

  test('watch mengembalikan nilai bawaan', () async {
    final SettingsRow row = await settings.watch().first;
    expect(row.bedtime, '21:00');
    expect(row.sleepTargetMinutes, 480);
    expect(row.defaultView, 'schedule');
    expect(row.hideTitleOnLockscreen, isFalse);
  });

  test('update hanya mengubah kolom yang diisi dan menambah mutasi', () async {
    await settings.update(
      const SettingsChanges(bedtime: '22:30', hideTitleOnLockscreen: true),
    );
    final SettingsRow row = await settings.watch().first;
    expect(row.bedtime, '22:30');
    expect(row.hideTitleOnLockscreen, isTrue);
    expect(row.sleepTargetMinutes, 480);
    expect(row.updatedAt, '2026-12-06T09:00:00.000Z');

    final OutboxEntry entry = (await outbox.pending()).single;
    expect(entry.entity, 'settings');
    final Map<String, Object?> payload =
        jsonDecode(entry.payloadJson) as Map<String, Object?>;
    expect(payload['bedtime'], '22:30');
    expect(payload['day_start_hour'], 4);
  });

  test('bawaan Pomodoro sama dengan server', () async {
    final SettingsRow row = await settings.watch().first;
    expect(row.pomodoroFocusMinutes, 25);
    expect(row.pomodoroShortBreakMinutes, 5);
    expect(row.pomodoroLongBreakMinutes, 15);
    expect(row.pomodoroCycles, 4);
  });

  test('update Pomodoro mengubah kolomnya dan ikut di mutasi', () async {
    await settings.update(
      const SettingsChanges(pomodoroFocusMinutes: 50, pomodoroCycles: 3),
    );
    final SettingsRow row = await settings.watch().first;
    expect(row.pomodoroFocusMinutes, 50);
    expect(row.pomodoroCycles, 3);
    expect(row.pomodoroShortBreakMinutes, 5);
    expect(row.pomodoroLongBreakMinutes, 15);

    final OutboxEntry entry = (await outbox.pending()).single;
    final Map<String, Object?> payload =
        jsonDecode(entry.payloadJson) as Map<String, Object?>;
    expect(payload['pomodoro_focus_minutes'], 50);
    expect(payload['pomodoro_short_break_minutes'], 5);
    expect(payload['pomodoro_long_break_minutes'], 15);
    expect(payload['pomodoro_cycles'], 3);
  });
}
