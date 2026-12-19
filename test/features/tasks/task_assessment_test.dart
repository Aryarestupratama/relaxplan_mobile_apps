import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late TaskRepository tasks;
  int counter = 0;
  final DateTime now = DateTime.utc(2026, 12, 19, 9);

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    String newId() => 'id-${++counter}';
    DateTime clock() => now;
    outbox = Outbox(db, newId: newId, clock: clock);
    tasks = TaskRepository(db, outbox, newId: newId, clock: clock);
  });
  tearDown(() => db.close());

  Future<Task> only() => db.select(db.tasks).getSingle();

  Future<Map<String, Object?>> lastPayload() async {
    final OutboxEntry last = (await outbox.pending()).last;
    return jsonDecode(last.payloadJson) as Map<String, Object?>;
  }

  test(
    'tugas baru tanpa penilaian: kolom kosong, prioritas dari draf',
    () async {
      await tasks.create(
        const TaskDraft(title: 'A', priority: TaskPriority.high),
      );

      final Task task = await only();
      expect(task.isImportant, isNull);
      expect(task.isUrgent, isNull);
      expect(task.priority, TaskPriority.high);
      final Map<String, Object?> payload = await lastPayload();
      expect(payload.containsKey('is_important'), isTrue);
      expect(payload['is_important'], isNull);
      expect(payload['is_urgent'], isNull);
    },
  );

  test('tugas baru yang dinilai menurunkan prioritas dari kuadran', () async {
    await tasks.create(
      const TaskDraft(
        title: 'A',
        priority: TaskPriority.low,
        isImportant: true,
        isUrgent: true,
      ),
    );

    final Task task = await only();
    expect(task.isImportant, isTrue);
    expect(task.isUrgent, isTrue);
    expect(task.priority, TaskPriority.high);
    final Map<String, Object?> payload = await lastPayload();
    expect(payload['is_important'], true);
    expect(payload['is_urgent'], true);
    expect(payload['priority'], TaskPriority.high);
  });

  test('penilaian setengah terisi pada tugas baru tidak disimpan', () async {
    await tasks.create(
      const TaskDraft(
        title: 'A',
        priority: TaskPriority.high,
        isImportant: true,
      ),
    );

    final Task task = await only();
    expect(task.isImportant, isNull);
    expect(task.isUrgent, isNull);
    expect(task.priority, TaskPriority.high);
  });

  group('setAssessment', () {
    const List<(bool, bool, int)> cases = <(bool, bool, int)>[
      (true, true, TaskPriority.high),
      (true, false, TaskPriority.medium),
      (false, true, TaskPriority.medium),
      (false, false, TaskPriority.low),
    ];

    for (final (bool important, bool urgent, int priority) in cases) {
      test(
        'penting=$important mendesak=$urgent menjadi prioritas $priority',
        () async {
          final String id = await tasks.create(
            const TaskDraft(title: 'A', dueDate: '2026-12-30'),
          );

          await tasks.setAssessment(id, important: important, urgent: urgent);

          final Task task = await only();
          expect(task.isImportant, important);
          expect(task.isUrgent, urgent);
          expect(task.priority, priority);
          expect(task.dueDate, '2026-12-30');
        },
      );
    }

    test('mengantre mutasi upsert dengan penilaian dan prioritas', () async {
      final String id = await tasks.create(const TaskDraft(title: 'A'));
      await tasks.setAssessment(id, important: false, urgent: true);

      final OutboxEntry last = (await outbox.pending()).last;
      expect(last.entity, 'task');
      expect(last.entityId, id);
      final Map<String, Object?> payload = await lastPayload();
      expect(payload['is_important'], false);
      expect(payload['is_urgent'], true);
      expect(payload['priority'], TaskPriority.medium);
    });

    test('tugas tidak ada melempar TaskNotFoundException', () async {
      expect(
        () => tasks.setAssessment('tidak-ada', important: true, urgent: true),
        throwsA(isA<TaskNotFoundException>()),
      );
    });
  });

  test('update formulir tidak menghapus penilaian yang tersimpan', () async {
    final String id = await tasks.create(const TaskDraft(title: 'A'));
    await tasks.setAssessment(id, important: true, urgent: false);

    await tasks.update(id, const TaskDraft(title: 'A diubah'));

    final Task task = await only();
    expect(task.title, 'A diubah');
    expect(task.isImportant, isTrue);
    expect(task.isUrgent, isFalse);
  });
}
