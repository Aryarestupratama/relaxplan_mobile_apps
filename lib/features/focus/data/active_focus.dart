import 'dart:convert';

import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';

/// Sesi fokus atau istirahat yang sedang berjalan (FR-P023, FR-P024,
/// ADR-P07, RULE-P075).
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
    this.kind = FocusKind.focus,
    this.cycle = 1,
    this.cycles = AppConstants.defaultPomodoroCycles,
  }) : startedAt = startedAt.toUtc();

  /// Cap waktu mulai, UTC (RULE-P033).
  final DateTime startedAt;
  final int plannedSeconds;

  /// ID tugas yang diikat; null bila sesi tanpa tugas. Pada istirahat ini
  /// hanya dibawa ke sesi fokus berikutnya; istirahat sendiri tidak dicatat
  /// sebagai kerja pada tugas.
  final String? taskId;

  /// Salah satu [FocusKind].
  final String kind;

  /// Urutan sesi fokus dalam siklus (mulai 1). Istirahat membawa urutan
  /// sesi fokus yang mendahuluinya.
  final int cycle;

  /// Jumlah sesi fokus per siklus saat sesi dimulai; sesi fokus terakhir
  /// diikuti istirahat panjang.
  final int cycles;

  bool get isBreak => kind != FocusKind.focus;

  DateTime get endsAt => startedAt.add(Duration(seconds: plannedSeconds));

  /// Salinan dengan lama rencana ditambah [seconds] (Perpanjang 5 menit).
  ActiveFocus extendedBy(int seconds) {
    return ActiveFocus(
      startedAt: startedAt,
      plannedSeconds: plannedSeconds + seconds,
      taskId: taskId,
      kind: kind,
      cycle: cycle,
      cycles: cycles,
    );
  }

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

  /// Bentuk simpan. `v` memungkinkan perubahan bentuk di task berikutnya;
  /// kunci yang tidak ada (disimpan TASK-P075) dibaca sebagai sesi fokus
  /// urutan 1.
  String encode() {
    return jsonEncode(<String, Object?>{
      'v': 1,
      'started_at': startedAt.toIso8601String(),
      'planned_seconds': plannedSeconds,
      'task_id': taskId,
      'kind': kind,
      'cycle': cycle,
      'cycles': cycles,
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
      final Object? kind = map['kind'];
      final Object? cycle = map['cycle'];
      final Object? cycles = map['cycles'];
      if (started is! String || planned is! int || planned <= 0) {
        return null;
      }
      if (kind != null && !(kind is String && FocusKind.all.contains(kind))) {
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
        kind: kind is String ? kind : FocusKind.focus,
        cycle: cycle is int && cycle >= 1 ? cycle : 1,
        cycles: cycles is int && cycles >= 1
            ? cycles
            : AppConstants.defaultPomodoroCycles,
      );
    } on FormatException {
      return null;
    }
  }
}
