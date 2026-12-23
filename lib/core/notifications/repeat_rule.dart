import 'dart:convert';

enum RepeatFreq { daily, weekly, monthly, yearly }

/// Aturan pengulangan (FR-P056, ADR-P20), disimpan di `repeat_rule` sebagai
/// `{"freq":"weekly","weekdays":[1,3],"until":"2027-06-30","count":10}`.
/// Selain `freq` bersifat opsional; `weekdays` 1 (Senin) s.d. 7 (Minggu).
class RepeatRule {
  const RepeatRule({
    required this.freq,
    this.weekdays = const <int>{},
    this.until,
    this.count,
  });

  final RepeatFreq freq;
  final Set<int> weekdays;

  /// Tanggal terakhir (ikut dihitung), di UTC.
  final DateTime? until;

  /// Jumlah kemunculan, termasuk yang pertama.
  final int? count;

  bool get isBounded => until != null || count != null;

  /// Bentuk JSON yang dibaca [parse]; `weekdays` hanya untuk mingguan.
  Map<String, Object?> toMap() {
    final DateTime? end = until;
    return <String, Object?>{
      'freq': freq.name,
      if (freq == RepeatFreq.weekly && weekdays.isNotEmpty)
        'weekdays': weekdays.toList()..sort(),
      if (end != null) 'until': end.toIso8601String().substring(0, 10),
      if (count != null) 'count': count,
    };
  }

  String encode() => jsonEncode(toMap());

  /// Null bila kosong atau tidak dikenal (diperlakukan tidak berulang).
  static RepeatRule? parse(String? text) {
    if (text == null) {
      return null;
    }
    try {
      final Object? json = jsonDecode(text);
      if (json is! Map<String, Object?>) {
        return null;
      }
      final RepeatFreq? freq = RepeatFreq.values.asNameMap()[json['freq']];
      if (freq == null) {
        return null;
      }
      final Object? days = json['weekdays'];
      final Object? until = json['until'];
      final Object? count = json['count'];
      final DateTime? end = until is String
          ? DateTime.tryParse('${until}T00:00:00Z')
          : null;
      return RepeatRule(
        freq: freq,
        weekdays: <int>{
          if (days is List<Object?>)
            for (final Object? d in days)
              if (d is int && d >= 1 && d <= 7) d,
        },
        until: end,
        count: count is int && count > 0 ? count : null,
      );
    } on FormatException {
      return null;
    }
  }

  /// Tanggal kemunculan (UTC) mulai [start], selalu dihitung dari [start].
  Iterable<DateTime> occurrences(DateTime start) sync* {
    final DateTime first = DateTime.utc(start.year, start.month, start.day);
    final Set<int> days = weekdays.isEmpty ? <int>{first.weekday} : weekdays;
    int emitted = 0;
    // Batas putaran: sekitar 50 tahun untuk harian.
    for (int i = 0; i < 20000; i++) {
      final DateTime date = switch (freq) {
        RepeatFreq.daily ||
        RepeatFreq.weekly => first.add(Duration(days: i)),
        RepeatFreq.monthly => _clamped(first.year, first.month + i, first.day),
        RepeatFreq.yearly => _clamped(first.year + i, first.month, first.day),
      };
      final DateTime? end = until;
      if ((end != null && date.isAfter(end)) || date.year > 9999) {
        return;
      }
      if (freq == RepeatFreq.weekly && !days.contains(date.weekday)) {
        continue;
      }
      yield date;
      emitted++;
      if (emitted == count) {
        return;
      }
    }
  }

  /// Bulan yang lebih pendek memakai hari terakhirnya.
  static DateTime _clamped(int year, int month, int day) {
    final int last = DateTime.utc(year, month + 1, 0).day;
    return DateTime.utc(year, month, day < last ? day : last);
  }
}
