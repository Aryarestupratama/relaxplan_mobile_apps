import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/features/notes/ui/tracker_labels.dart';

Note _note(
  String id,
  String date,
  String topic, {
  String? taskId,
  bool deleted = false,
  String updated = '2026-12-01T00:00:00Z',
}) => Note(
  id: id,
  taskId: taskId,
  categoryId: null,
  noteDate: date,
  topic: topic,
  body: null,
  understanding: null,
  isPinned: false,
  createdAt: updated,
  updatedAt: updated,
  isDeleted: deleted,
);

FocusSession _session(String start, int seconds, {String kind = 'focus'}) =>
    FocusSession(
      id: 's-$start',
      taskId: null,
      kind: kind,
      plannedSeconds: seconds,
      actualSeconds: seconds,
      startedAt: start,
      endedAt: start,
      completed: true,
      createdAt: start,
      updatedAt: start,
      isDeleted: false,
    );

void main() {
  // Kamis 3 Des 2026; minggu 30 Nov sampai 6 Des.
  StudyTracker build({
    List<Note> notes = const <Note>[],
    List<FocusSession> sessions = const <FocusSession>[],
    List<Task> tasks = const <Task>[],
    List<Subtask> subtasks = const <Subtask>[],
  }) => StudyTracker.build(
    today: '2026-12-03',
    notes: notes,
    sessions: sessions,
    tasks: tasks,
    subtasks: subtasks,
    dateOfSession: (s) => s.substring(0, 10),
  );

  test('minggu berjalan Senin sampai Minggu', () {
    final StudyTracker t = build();
    expect(t.days.first.date, '2026-11-30');
    expect(t.days.last.date, '2026-12-06');
    expect(t.days.where((d) => d.isToday).single.date, '2026-12-03');
    expect(t.studiedDays, 0);
  });

  test('hari belajar dari catatan atau sesi fokus; jeda tidak dihitung', () {
    final StudyTracker t = build(
      notes: <Note>[
        _note('1', '2026-11-30', 'A'),
        _note('2', '2026-12-01', 'B', deleted: true),
        _note('3', '2026-11-20', 'Minggu lalu'),
      ],
      sessions: <FocusSession>[
        _session('2026-12-02T08:00:00Z', 1500),
        _session('2026-12-04T08:00:00Z', 300, kind: 'short_break'),
      ],
    );
    final Set<String> studied = <String>{
      for (final StudyDay d in t.days)
        if (d.studied) d.date,
    };
    expect(studied, <String>{'2026-11-30', '2026-12-02'});
    expect(t.noteCount, 1);
    expect(t.focusSeconds, 1500);
  });

  test('topik dihitung unik tanpa membedakan huruf besar', () {
    final StudyTracker t = build(
      notes: <Note>[
        _note('1', '2026-12-01', 'Entropi'),
        _note('2', '2026-12-02', ' entropi '),
        _note('3', '2026-12-02', 'Siklus Carnot'),
      ],
    );
    expect(t.topicCount, 2);
    expect(t.recentTopics, hasLength(2));
  });

  test('topik terakhir terurut dari yang terbaru dan dibatasi', () {
    final StudyTracker t = build(
      notes: <Note>[
        for (int i = 1; i <= 8; i++) _note('$i', '2026-11-0$i', 'T$i'),
      ],
    );
    expect(t.recentTopics.length, StudyTracker.recentTopicsMax);
    expect(t.recentTopics.first, 'T8');
  });

  test('durasi fokus', () {
    expect(TrackerLabels.duration(7800), '2j 10m');
    expect(TrackerLabels.duration(7200), '2j');
    expect(TrackerLabels.duration(2700), '45m');
    expect(TrackerLabels.duration(0), '0m');
  });
}
