import 'package:relaxplan/core/db/app_database.dart';

/// Satu kelompok daftar; [date] null berarti kelompok yang disematkan.
typedef NoteGroup = ({String? date, List<Note> notes});

/// Menyaring menurut kategori dan kata cari (topik atau judul tugas), lalu
/// mengelompokkan: yang disematkan dulu, sisanya per tanggal. [notes] sudah
/// terurut tanggal terbaru.
List<NoteGroup> groupNotes(
  List<Note> notes, {
  required Map<String, String> taskTitles,
  String query = '',
  String? categoryId,
}) {
  final String needle = query.trim().toLowerCase();
  final List<Note> pinned = <Note>[];
  final Map<String, List<Note>> byDate = <String, List<Note>>{};
  for (final Note note in notes) {
    if (categoryId != null && note.categoryId != categoryId) {
      continue;
    }
    final String haystack = '${note.topic}\n${taskTitles[note.taskId] ?? ''}';
    if (!haystack.toLowerCase().contains(needle)) {
      continue;
    }
    if (note.isPinned) {
      pinned.add(note);
    } else {
      byDate.putIfAbsent(note.noteDate, () => <Note>[]).add(note);
    }
  }
  return <NoteGroup>[
    if (pinned.isNotEmpty) (date: null, notes: pinned),
    for (final MapEntry<String, List<Note>> e in byDate.entries)
      (date: e.key, notes: e.value),
  ];
}
