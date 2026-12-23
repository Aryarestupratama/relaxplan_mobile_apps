import 'dart:convert';

import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Kemunculan berikutnya tugas berulang (FR-P056, ADR-P20). `repeat_rule`
/// membawa dua kunci tambahan: `start` (tanggal awal seri, agar dihitung
/// dari sana dan `count` berlaku) dan `from` (ID tugas sebelumnya).
abstract final class TaskRepeat {
  /// Null bila tidak berulang, tanpa tenggat, atau seri sudah berakhir.
  /// Kemunculan yang sudah lewat sebelum [today] dilompati (OQ-P161).
  static ({String date, String rule})? next({
    required String id,
    required String? repeatRule,
    required String? dueDate,
    required String today,
  }) {
    final RepeatRule? rule = RepeatRule.parse(repeatRule);
    if (rule == null || repeatRule == null || dueDate == null) {
      return null;
    }
    final Map<String, Object?> json =
        jsonDecode(repeatRule) as Map<String, Object?>;
    final Object? stored = json['start'];
    final String start = stored is String ? stored : dueDate;
    final DateTime? anchor = FloatingTime.parseDate(start);
    if (anchor == null) {
      return null;
    }
    for (final DateTime date in rule.occurrences(anchor)) {
      final String day = FloatingTime.formatDate(date);
      if (day.compareTo(dueDate) > 0 && day.compareTo(today) >= 0) {
        return (
          date: day,
          rule: jsonEncode(<String, Object?>{
            ...json,
            'start': start,
            'from': id,
          }),
        );
      }
    }
    return null;
  }

  /// `repeat_rule` setelah pengguna mengubah pengulangan di formulir. Seri
  /// dihitung ulang dari [dueDate], kecuali frekuensi dan tanggalnya tetap
  /// dan akhirnya bukan jumlah kali (agar jangkar tanggal 29 s.d. 31 tidak
  /// hilang). Penanda `from` dipertahankan.
  static String? edited({
    required RepeatRule? rule,
    required String? previous,
    required String? previousDueDate,
    required String dueDate,
  }) {
    if (rule == null) {
      return null;
    }
    final RepeatRule? before = RepeatRule.parse(previous);
    final Map<String, Object?> old = previous == null || before == null
        ? const <String, Object?>{}
        : jsonDecode(previous) as Map<String, Object?>;
    final bool keepStart =
        rule.count == null &&
        rule.freq == before?.freq &&
        previousDueDate == dueDate;
    final Object? start = old['start'];
    final Object? from = old['from'];
    return jsonEncode(<String, Object?>{
      ...rule.toMap(),
      if (keepStart && start is String) 'start': start,
      if (from is String) 'from': from,
    });
  }

  /// Potongan teks yang menandai tugas lanjutan dari [id].
  static String fromMarker(String id) => '"from":${jsonEncode(id)}';
}
