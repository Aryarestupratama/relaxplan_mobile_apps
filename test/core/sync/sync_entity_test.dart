import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/sync/outbox.dart';

void main() {
  test('nama kontrak tiap entitas', () {
    final List<String> names = <String>[
      for (final SyncEntity entity in SyncEntity.values) entity.wireName,
    ];
    expect(names, <String>[
      'category',
      'plan',
      'task',
      'subtask',
      'settings',
      'focus_session',
      'note',
      'link',
      'attachment',
      'sleep_log',
      'event_reminder',
    ]);
  });

  test('link dan attachment dikenal (Fase 3, TASK-P100)', () {
    expect(SyncEntity.fromWire('link'), SyncEntity.link);
    expect(SyncEntity.fromWire('attachment'), SyncEntity.attachment);
  });

  test('sleep_log dikenal (Fase 3, TASK-P122)', () {
    expect(SyncEntity.fromWire('sleep_log'), SyncEntity.sleepLog);
    expect(SyncEntity.fromWire('sleepLog'), isNull);
  });

  test('fromWire mengenali nama kontrak, bukan nama Dart', () {
    expect(SyncEntity.fromWire('focus_session'), SyncEntity.focusSession);
    expect(SyncEntity.fromWire('task'), SyncEntity.task);
    expect(SyncEntity.fromWire('focusSession'), isNull);
  });

  test('fromWire mengembalikan null untuk entitas yang belum dikenal', () {
    expect(SyncEntity.fromWire('tag'), isNull);
    expect(SyncEntity.fromWire(''), isNull);
    expect(SyncEntity.fromWire(null), isNull);
  });
}
