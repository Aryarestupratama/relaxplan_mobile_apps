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
    ]);
  });

  test('fromWire mengenali nama kontrak, bukan nama Dart', () {
    expect(SyncEntity.fromWire('focus_session'), SyncEntity.focusSession);
    expect(SyncEntity.fromWire('task'), SyncEntity.task);
    expect(SyncEntity.fromWire('focusSession'), isNull);
  });

  test('fromWire mengembalikan null untuk entitas yang belum dikenal', () {
    expect(SyncEntity.fromWire('attachment'), isNull);
    expect(SyncEntity.fromWire(''), isNull);
    expect(SyncEntity.fromWire(null), isNull);
  });
}
