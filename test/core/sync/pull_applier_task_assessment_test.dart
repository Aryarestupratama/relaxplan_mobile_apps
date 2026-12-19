import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';

JsonMap _task(String updatedAt, {bool? important, bool? urgent}) {
  return <String, Object?>{
    'entity': 'task',
    'id': 't1',
    'deleted': false,
    'updated_at': updatedAt,
    'data': <String, Object?>{
      'title': 'Dari server',
      'priority': 2,
      'status': 0,
      'is_important': important,
      'is_urgent': urgent,
    },
  };
}

void main() {
  late AppDatabase db;
  late PullApplier applier;
  const Set<String> none = <String>{};

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    applier = PullApplier(db);
  });
  tearDown(() => db.close());

  Future<Task> only() => db.select(db.tasks).getSingle();

  test('pull menyimpan penilaian dan dapat mengosongkannya lagi', () async {
    await applier.apply(
      <JsonMap>[
        _task('2026-12-19T09:00:00.000000Z', important: true, urgent: false),
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    Task task = await only();
    expect(task.isImportant, isTrue);
    expect(task.isUrgent, isFalse);

    await applier.apply(
      <JsonMap>[_task('2026-12-19T10:00:00.000000Z')],
      pendingKeys: none,
      forceKeys: none,
    );
    task = await only();
    expect(task.isImportant, isNull);
    expect(task.isUrgent, isNull);
  });
}
