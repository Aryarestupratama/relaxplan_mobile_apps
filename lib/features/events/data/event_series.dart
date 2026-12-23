import 'dart:convert';

import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Pemecahan seri acara untuk "ini dan seterusnya" (FR-P056, ADR-P20).
abstract final class EventSeries {
  /// Aturan lama yang berakhir sehari sebelum [occurrence].
  static String truncated(String previous, String occurrence) {
    final Map<String, Object?> json =
        jsonDecode(previous) as Map<String, Object?>;
    final DateTime date = DateTime.parse('${occurrence}T00:00:00Z');
    return jsonEncode(
      <String, Object?>{
        ...json,
        'until': FloatingTime.formatDate(
          date.subtract(const Duration(days: 1)),
        ),
      }..remove('count'),
    );
  }

  /// Aturan seri baru yang mulai pada [newStart]. [rule] dari formulir;
  /// jumlah kali yang tidak diubah dikurangi kemunculan yang sudah dipakai
  /// seri lama, dan jangkar tanggal dipertahankan bila tanggal tidak dipindah.
  static String? following({
    required RepeatRule? rule,
    required String previous,
    required String startsOn,
    required String occurrence,
    required String newStart,
  }) {
    if (rule == null) {
      return null;
    }
    final RepeatRule? old = RepeatRule.parse(previous);
    final DateTime? first = FloatingTime.parseDate(startsOn);
    final DateTime? next = FloatingTime.parseDate(newStart);
    if (old == null || first == null || next == null) {
      return rule.encode();
    }
    int? count = rule.count;
    if (count != null && count == old.count) {
      count -= old
          .occurrences(first)
          .takeWhile(
            (DateTime d) =>
                FloatingTime.formatDate(d).compareTo(occurrence) < 0,
          )
          .length;
    }
    final int anchor = old.monthDay ?? first.day;
    final bool keepAnchor =
        newStart == occurrence && rule.freq == old.freq && anchor != next.day;
    return RepeatRule(
      freq: rule.freq,
      weekdays: rule.weekdays,
      until: rule.until,
      count: count,
      monthDay: keepAnchor ? anchor : null,
    ).encode();
  }
}
