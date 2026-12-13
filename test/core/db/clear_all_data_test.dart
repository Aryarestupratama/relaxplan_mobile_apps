import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/features/inbox/data/inbox_repository.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/focus/data/focus_session_draft.dart';
import 'package:relaxplan/features/focus/data/focus_session_repository.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';

void main() {
  late AppDatabase db;
  final DateTime now = DateTime.utc(2026, 12, 7, 9);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test(
    'clearAllData mengosongkan semua tabel dan memulihkan pengaturan',
    () async {
      int counter = 0;
      final Outbox outbox = Outbox(
        db,
        newId: () => 'm-${++counter}',
        clock: () => now,
      );
      final TaskRepository tasks = TaskRepository(
        db,
        outbox,
        newId: () => 'id-${++counter}',
        clock: () => now,
      );
      final SettingsRepository settings = SettingsRepository(
        db,
        outbox,
        clock: () => now,
      );

      final FocusSessionRepository focus = FocusSessionRepository(
        db,
        outbox,
        newId: () => 'focus-${++counter}',
        clock: () => now,
      );

      await tasks.create(const TaskDraft(title: 'Tugas contoh'));
      await focus.record(
        FocusSessionDraft(
          kind: FocusKind.focus,
          plannedSeconds: 1500,
          actualSeconds: 1500,
          startedAt: now,
          endedAt: now.add(const Duration(minutes: 25)),
          completed: true,
        ),
      );
      expect(await db.select(db.focusSessions).get(), isNotEmpty);
      await InboxRepository(db).record(<InboxEntryDraft>[
        InboxEntryDraft(
          reminderKey: 'task:x:offset:0',
          fireAt: now,
          channel: ReminderChannel.deadline,
          title: 'Judul',
          body: 'Isi',
          payload: 'task:x',
        ),
      ], now: now);
      expect(await db.select(db.inboxNotifications).get(), isNotEmpty);
      await settings.update(const SettingsChanges(bedtime: '23:00'));
      expect(await db.select(db.tasks).get(), isNotEmpty);
      expect(await outbox.pending(), isNotEmpty);

      await db.clearAllData();

      expect(await db.select(db.tasks).get(), isEmpty);
      expect(await db.select(db.subtasks).get(), isEmpty);
      expect(await db.select(db.categories).get(), isEmpty);
      expect(await db.select(db.plans).get(), isEmpty);
      expect(await db.select(db.focusSessions).get(), isEmpty);
      expect(await db.select(db.inboxNotifications).get(), isEmpty);
      expect(await outbox.pending(), isEmpty);
      final SettingsRow row = await settings.watch().first;
      expect(row.bedtime, '21:00');
    },
  );
}
