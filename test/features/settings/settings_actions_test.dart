import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';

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

  test('jam tidur tersimpan dalam bentuk HH:mm dan masuk antrean', () async {
    expect(await actions.setBedtime('22:30'), isTrue);

    expect((await repository.read()).bedtime, '22:30');
    expect((await lastPayload())['bedtime'], '22:30');
  });

  test('jam tidur yang salah ditolak tanpa mengubah apa pun', () async {
    expect(await actions.setBedtime('25:00'), isFalse);
    expect(await actions.setBedtime('9:00'), isFalse);
    expect(await actions.setBedtime(''), isFalse);

    expect((await repository.read()).bedtime, '21:00');
    expect(await outbox.pending(), isEmpty);
  });

  test('target tidur 240 sampai 720 menit diterima', () async {
    expect(await actions.setSleepTargetMinutes(420), isTrue);
    expect(await actions.setSleepTargetMinutes(240), isTrue);
    expect(await actions.setSleepTargetMinutes(720), isTrue);

    expect((await repository.read()).sleepTargetMinutes, 720);
    expect((await lastPayload())['sleep_target_minutes'], 720);
  });

  test('target tidur di luar batas server ditolak tanpa menulis', () async {
    expect(await actions.setSleepTargetMinutes(239), isFalse);
    expect(await actions.setSleepTargetMinutes(721), isFalse);

    expect((await repository.read()).sleepTargetMinutes, 480);
    expect(await outbox.pending(), isEmpty);
  });

  test('pengingat tidur dan pesan tengah tidur dimatikan terpisah', () async {
    expect(await actions.setSleepReminderEnabled(enabled: false), isTrue);

    SettingsRow row = await repository.read();
    expect(row.sleepReminderEnabled, isFalse);
    expect(row.midsleepAffirmationEnabled, isTrue);
    expect((await lastPayload())['sleep_reminder_enabled'], false);

    expect(await actions.setMidsleepAffirmationEnabled(enabled: false), isTrue);

    row = await repository.read();
    expect(row.sleepReminderEnabled, isFalse);
    expect(row.midsleepAffirmationEnabled, isFalse);
    expect((await lastPayload())['midsleep_affirmation_enabled'], false);
  });

  test('saran jam tidur dimatikan dan dinyalakan, tersinkron', () async {
    expect((await repository.read()).sleepConflictHintEnabled, isTrue);

    expect(await actions.setSleepConflictHintEnabled(enabled: false), isTrue);
    expect((await repository.read()).sleepConflictHintEnabled, isFalse);
    expect((await lastPayload())['sleep_conflict_hint_enabled'], false);

    expect(await actions.setSleepConflictHintEnabled(enabled: true), isTrue);
    expect((await repository.read()).sleepConflictHintEnabled, isTrue);
    expect((await lastPayload())['sleep_conflict_hint_enabled'], true);
  });

  test('kegagalan repository menjadi false tanpa melempar', () async {
    final SettingsActions failing = SettingsActions(_ThrowingRepository());

    expect(await failing.setDayStartHour(2), isFalse);
    expect(await failing.setReminderOffsets(<int>{0}), isFalse);
    expect(await failing.setBedtime('22:00'), isFalse);
    expect(await failing.setSleepTargetMinutes(420), isFalse);
    expect(await failing.setSleepReminderEnabled(enabled: false), isFalse);
    expect(await failing.setSleepConflictHintEnabled(enabled: false), isFalse);
  });

  test('cara menilai prioritas tersimpan dan masuk antrean', () async {
    expect(await actions.setPriorityMethod('matrix'), isTrue);

    expect((await repository.read()).priorityMethod, 'matrix');
    expect((await lastPayload())['priority_method'], 'matrix');
  });

  test('cara menilai prioritas selain level dan matrix ditolak', () async {
    expect(await actions.setPriorityMethod('lain'), isFalse);

    expect((await repository.read()).priorityMethod, 'level');
  });

  test('tampilan jadwal tersimpan dan masuk antrean', () async {
    expect(await actions.setDefaultView('kanban'), isTrue);

    expect((await repository.read()).defaultView, 'kanban');
    expect((await lastPayload())['default_view'], 'kanban');
  });

  test('tampilan jadwal selain schedule, matrix, kanban ditolak', () async {
    expect(await actions.setDefaultView('list'), isFalse);
    expect(await actions.setDefaultView('lain'), isFalse);

    expect((await repository.read()).defaultView, 'schedule');
  });

  test('tema tersimpan dan masuk antrean', () async {
    expect(await actions.setTheme('mint'), isTrue);

    expect((await repository.read()).theme, 'mint');
    expect((await lastPayload())['theme'], 'mint');
  });

  test('tema yang tidak dikenal ditolak dan tema lama tetap', () async {
    expect(await actions.setTheme('biru'), isFalse);
    expect(await actions.setTheme('Mint'), isFalse);

    expect((await repository.read()).theme, 'lavender');
  });

  test('normalizeTheme: kosong atau tak dikenal menjadi lavender', () {
    expect(SettingsChoices.normalizeTheme('persik'), 'persik');
    expect(SettingsChoices.normalizeTheme(null), 'lavender');
    expect(SettingsChoices.normalizeTheme('biru'), 'lavender');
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
