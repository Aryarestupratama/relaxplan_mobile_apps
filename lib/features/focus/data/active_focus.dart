import 'dart:convert';

import 'package:relaxplan/core/api/json_map.dart';

/// Sesi fokus yang sedang berjalan (FR-P023, ADR-P07, RULE-P075).
///
/// Sisa waktu selalu dihitung dari [startedAt] dan jam sistem yang diberikan
/// pemanggil, tidak dari hitungan mundur di dalam proses, sehingga benar
/// setelah aplikasi di latar belakang, layar mati, atau proses dimatikan.
/// Hanya angka, cap waktu, dan ID tugas; tanpa judul (RULE-P040).
class ActiveFocus {
  ActiveFocus({
    required DateTime startedAt,
    required this.plannedSeconds,
    this.taskId,
  }) : startedAt = startedAt.toUtc();

  /// Cap waktu mulai, UTC (RULE-P033).
  final DateTime startedAt;
  final int plannedSeconds;

  /// ID tugas yang diikat; null bila sesi tanpa tugas.
  final String? taskId;

  DateTime get endsAt => startedAt.add(Duration(seconds: plannedSeconds));

  /// Waktu yang sudah berjalan pada [now], dibatasi 0..[plannedSeconds].
  /// Jam sistem yang mundur melewati awal sesi dianggap belum berjalan.
  Duration elapsed(DateTime now) {
    final Duration raw = now.toUtc().difference(startedAt);
    final Duration planned = Duration(seconds: plannedSeconds);
    if (raw.isNegative) {
      return Duration.zero;
    }
    return raw > planned ? planned : raw;
  }

  /// Sisa waktu pada [now], tidak pernah negatif.
  Duration remaining(DateTime now) =>
      Duration(seconds: plannedSeconds) - elapsed(now);

  /// Waktu sesi sudah habis pada [now]?
  bool isDue(DateTime now) => !now.toUtc().isBefore(endsAt);

  /// Bentuk simpan. `v` memungkinkan perubahan bentuk di task berikutnya.
  String encode() {
    return jsonEncode(<String, Object?>{
      'v': 1,
      'started_at': startedAt.toIso8601String(),
      'planned_seconds': plannedSeconds,
      'task_id': taskId,
    });
  }

  /// Membaca hasil [encode]; null bila rusak atau tak masuk akal.
  static ActiveFocus? decode(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        return null;
      }
      final JsonMap map = decoded;
      final Object? started = map['started_at'];
      final Object? planned = map['planned_seconds'];
      final Object? task = map['task_id'];
      if (started is! String || planned is! int || planned <= 0) {
        return null;
      }
      final DateTime? startedAt = DateTime.tryParse(started);
      if (startedAt == null) {
        return null;
      }
      return ActiveFocus(
        startedAt: startedAt,
        plannedSeconds: planned,
        taskId: task is String && task.isNotEmpty ? task : null,
      );
    } on FormatException {
      return null;
    }
  }
}
