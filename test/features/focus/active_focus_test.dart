import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';

void main() {
  final DateTime start = DateTime.utc(2026, 12, 12, 10);
  ActiveFocus session({String? taskId}) =>
      ActiveFocus(startedAt: start, plannedSeconds: 1500, taskId: taskId);

  test('endsAt = mulai + lama rencana', () {
    expect(session().endsAt, DateTime.utc(2026, 12, 12, 10, 25));
  });

  test('sisa dan waktu berjalan dihitung dari jam sistem', () {
    final DateTime now = start.add(const Duration(minutes: 10));
    expect(session().elapsed(now), const Duration(minutes: 10));
    expect(session().remaining(now), const Duration(minutes: 15));
    expect(session().isDue(now), isFalse);
  });

  test('tepat saat habis dan sesudahnya: sisa nol, berjalan dibatasi', () {
    final DateTime end = start.add(const Duration(minutes: 25));
    expect(session().isDue(end), isTrue);
    expect(session().remaining(end), Duration.zero);

    final DateTime later = start.add(const Duration(hours: 3));
    expect(session().isDue(later), isTrue);
    expect(session().remaining(later), Duration.zero);
    expect(session().elapsed(later), const Duration(minutes: 25));
  });

  test('jam sistem mundur melewati awal: dianggap belum berjalan', () {
    final DateTime before = start.subtract(const Duration(minutes: 5));
    expect(session().elapsed(before), Duration.zero);
    expect(session().remaining(before), const Duration(minutes: 25));
    expect(session().isDue(before), isFalse);
  });

  test('jam lokal dan UTC untuk instan yang sama memberi hasil sama', () {
    final DateTime now = start.add(const Duration(minutes: 7));
    final DateTime asLocal = now.toLocal();
    expect(session().remaining(asLocal), session().remaining(now));
    expect(session().isDue(asLocal), session().isDue(now));
    expect(
      ActiveFocus(startedAt: start.toLocal(), plannedSeconds: 60).startedAt,
      start,
    );
  });

  test('encode lalu decode mengembalikan nilai yang sama', () {
    final ActiveFocus back = ActiveFocus.decode(
      session(taskId: 'task-1').encode(),
    )!;
    expect(back.startedAt, start);
    expect(back.plannedSeconds, 1500);
    expect(back.taskId, 'task-1');

    final ActiveFocus noTask = ActiveFocus.decode(session().encode())!;
    expect(noTask.taskId, isNull);
  });

  test('decode data kosong, rusak, atau tak masuk akal memberi null', () {
    expect(ActiveFocus.decode(null), isNull);
    expect(ActiveFocus.decode(''), isNull);
    expect(ActiveFocus.decode('bukan json'), isNull);
    expect(ActiveFocus.decode('[1,2]'), isNull);
    expect(ActiveFocus.decode('{"planned_seconds":60}'), isNull);
    expect(
      ActiveFocus.decode(
        '{"started_at":"2026-12-12T10:00:00.000Z","planned_seconds":0}',
      ),
      isNull,
    );
    expect(
      ActiveFocus.decode('{"started_at":"kemarin","planned_seconds":60}'),
      isNull,
    );
  });

  test('bentuk simpan hanya memuat angka, cap waktu, dan ID', () {
    final String raw = session(taskId: 'task-1').encode();
    expect(raw, contains('"started_at"'));
    expect(raw, contains('"planned_seconds"'));
    expect(raw, contains('"task_id":"task-1"'));
    expect(raw, isNot(contains('title')));
  });

  test('jenis, urutan, dan siklus ikut tersimpan', () {
    final ActiveFocus back = ActiveFocus.decode(
      ActiveFocus(
        startedAt: start,
        plannedSeconds: 300,
        taskId: 'task-1',
        kind: FocusKind.shortBreak,
        cycle: 2,
        cycles: 4,
      ).encode(),
    )!;
    expect(back.kind, FocusKind.shortBreak);
    expect(back.isBreak, isTrue);
    expect(back.cycle, 2);
    expect(back.cycles, 4);
    expect(back.taskId, 'task-1');
    expect(session().isBreak, isFalse);
  });

  test('bentuk simpan lama (tanpa jenis) dibaca sebagai fokus urutan 1', () {
    final ActiveFocus old = ActiveFocus.decode(
      '{"v":1,"started_at":"2026-12-12T10:00:00.000Z",'
      '"planned_seconds":1500,"task_id":null}',
    )!;
    expect(old.kind, FocusKind.focus);
    expect(old.cycle, 1);
    expect(old.cycles, 4);
  });

  test('jenis yang tidak dikenal ditolak', () {
    expect(
      ActiveFocus.decode(
        '{"started_at":"2026-12-12T10:00:00.000Z","planned_seconds":60,'
        '"kind":"nap"}',
      ),
      isNull,
    );
  });

  test('extendedBy menambah lama rencana tanpa mengubah awal', () {
    final ActiveFocus longer = ActiveFocus(
      startedAt: start,
      plannedSeconds: 300,
      kind: FocusKind.shortBreak,
      cycle: 3,
    ).extendedBy(300);
    expect(longer.plannedSeconds, 600);
    expect(longer.startedAt, start);
    expect(longer.endsAt, DateTime.utc(2026, 12, 12, 10, 10));
    expect(longer.kind, FocusKind.shortBreak);
    expect(longer.cycle, 3);
  });
}
