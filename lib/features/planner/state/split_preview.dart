import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';

/// Usulan pembagian yang sedang disunting pengguna (FR-P014). Hanya di
/// memori sampai diterapkan (RULE-P031, RULE-P081). Tidak dapat diubah;
/// setiap suntingan menghasilkan salinan baru.
class SplitPreview {
  SplitPreview._(this.items, this.totalMinutes);

  /// Salinan awal dari jawaban server, diurutkan menurut tanggal. Total
  /// menit rencana diambil dari jumlah menit jawaban server dan tetap
  /// selama pratinjau disunting (OQ-P55d).
  factory SplitPreview.fromResult(SplitResult result) {
    int total = 0;
    for (final SplitItem item in result.items) {
      total += item.minutes;
    }
    return SplitPreview._(_sorted(result.items), total);
  }

  /// Selalu terurut menurut tanggal, paling awal lebih dulu.
  final List<SplitItem> items;

  /// Jumlah menit seluruh rencana menurut jawaban server (waktu per hari
  /// dikali jumlah hari). Menit tiap hari mengikuti porsinya terhadap
  /// total ini, supaya perkiraan di kartu dan estimasi tugas yang dibuat
  /// sejalan dengan porsi yang disunting.
  final int totalMinutes;

  int get totalPercent {
    int total = 0;
    for (final SplitItem item in items) {
      total += item.portionPercent;
    }
    return total;
  }

  /// FR-P014: total tetap 100%.
  bool get isBalanced => totalPercent == AppConstants.splitTotalPercent;

  /// Selisih terhadap 100: negatif berarti kurang, positif berarti lebih.
  int get difference => totalPercent - AppConstants.splitTotalPercent;

  /// Sekurangnya satu hari harus tersisa.
  bool get canRemoveDay => items.length > 1;

  bool canStep(int index, int delta) {
    if (index < 0 || index >= items.length) {
      return false;
    }
    final int current = items[index].portionPercent;
    return _clamp(current + delta) != current;
  }

  /// Mengubah porsi satu hari sebesar [delta] titik, dibatasi 1 sampai 100.
  SplitPreview stepPortion(int index, int delta) {
    if (index < 0 || index >= items.length) {
      return this;
    }
    final List<SplitItem> next = List<SplitItem>.of(items);
    next[index] = _withPortion(
      next[index],
      _clamp(next[index].portionPercent + delta),
    );
    return SplitPreview._(next, totalMinutes);
  }

  /// Memindahkan satu hari ke tanggal lain. Tanggal yang sudah dipakai hari
  /// lain ditolak (tetap sama), supaya satu hari hanya punya satu bagian.
  SplitPreview moveDay(int index, String date) {
    if (index < 0 || index >= items.length) {
      return this;
    }
    for (int i = 0; i < items.length; i++) {
      if (i != index && items[i].date == date) {
        return this;
      }
    }
    final List<SplitItem> next = List<SplitItem>.of(items);
    next[index] = next[index].copyWith(date: date);
    return SplitPreview._(_sorted(next), totalMinutes);
  }

  /// Mengubah jam mulai satu hari (mockup 15). Lama blok tetap: jam selesai
  /// ikut bergeser, paling akhir 23.59. Tanpa jam atau jam tidak sah:
  /// tidak berubah. Menit (porsi) tidak berubah.
  SplitPreview setStart(int index, String start) {
    if (index < 0 || index >= items.length) {
      return this;
    }
    final SplitItem item = items[index];
    final int? from = _minuteOf(item.startTime);
    final int? to = _minuteOf(item.endTime);
    final int? next = _minuteOf(start);
    if (from == null || to == null || next == null) {
      return this;
    }
    final int end = next + (to - from);
    final int capped = end > _lastMinute ? _lastMinute : end;
    if (capped <= next) {
      return this;
    }
    return _replace(
      index,
      item.copyWith(
        startTime: start,
        endTime: FloatingTime.formatTime(capped ~/ 60, capped % 60),
      ),
    );
  }

  /// Mengubah jam selesai satu hari. Harus sesudah jam mulai; bila tidak,
  /// tidak berubah. Menit (porsi) tidak berubah (`[Assumption]`, OQ-P98b).
  SplitPreview setEnd(int index, String end) {
    if (index < 0 || index >= items.length) {
      return this;
    }
    final SplitItem item = items[index];
    final int? from = _minuteOf(item.startTime);
    final int? to = _minuteOf(end);
    if (from == null || to == null || to <= from) {
      return this;
    }
    return _replace(index, item.copyWith(endTime: end));
  }

  SplitPreview _replace(int index, SplitItem item) {
    final List<SplitItem> next = List<SplitItem>.of(items);
    next[index] = item;
    return SplitPreview._(next, totalMinutes);
  }

  static int? _minuteOf(String? time) {
    final ({int hour, int minute})? parsed = FloatingTime.parseTime(time);
    return parsed == null ? null : parsed.hour * 60 + parsed.minute;
  }

  /// Menghapus satu hari. Porsi hari lain tidak berubah sendiri; pengguna
  /// menyeimbangkannya (atau memakai [evenOut]).
  SplitPreview removeDay(int index) {
    if (!canRemoveDay || index < 0 || index >= items.length) {
      return this;
    }
    final List<SplitItem> next = List<SplitItem>.of(items)..removeAt(index);
    return SplitPreview._(next, totalMinutes);
  }

  /// Membagi 100 sama rata; sisa satu poin per hari mulai dari hari paling
  /// awal (sama dengan perhitungan server).
  SplitPreview evenOut() {
    final int count = items.length;
    final int base = AppConstants.splitTotalPercent ~/ count;
    final int extra = AppConstants.splitTotalPercent % count;
    final List<SplitItem> next = <SplitItem>[
      for (int i = 0; i < count; i++)
        _withPortion(items[i], base + (i < extra ? 1 : 0)),
    ];
    return SplitPreview._(next, totalMinutes);
  }

  /// Tanggal yang boleh dipilih untuk memindahkan hari [index]: dari [from]
  /// sampai [to], tanpa hari yang dilewati dan tanpa tanggal yang sudah
  /// dipakai hari lain. Tanggal hari itu sendiri selalu termasuk.
  Set<String> openDates({
    required int index,
    required String from,
    required String to,
    required Set<int> skipWeekdays,
  }) {
    if (index < 0 || index >= items.length) {
      return <String>{};
    }
    final Set<String> taken = <String>{
      for (int i = 0; i < items.length; i++)
        if (i != index) items[i].date,
    };
    final Set<String> open = <String>{items[index].date};
    final DateTime? start = FloatingTime.parseDate(from);
    final DateTime? end = FloatingTime.parseDate(to);
    if (start == null || end == null) {
      return open;
    }
    DateTime day = start;
    // Batas pengaman; rentang resmi paling lama 31 hari.
    for (int guard = 0; guard < 400 && !day.isAfter(end); guard++) {
      final String text = FloatingTime.formatDate(day);
      if (!skipWeekdays.contains(day.weekday) && !taken.contains(text)) {
        open.add(text);
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return open;
  }

  /// Salinan dengan porsi baru dan menit yang mengikutinya (dibulatkan,
  /// paling sedikit 1 menit).
  SplitItem _withPortion(SplitItem item, int percent) {
    final int rounded =
        (totalMinutes * percent / AppConstants.splitTotalPercent).round();
    final int minutes = rounded < 1 ? 1 : rounded;
    return item.copyWith(
      portionPercent: percent,
      minutes: minutes,
      endTime: _endFor(item, minutes),
    );
  }

  /// Jam selesai baru bila menit berubah: jam mulai tetap, selesai = mulai +
  /// menit, paling akhir 23.59 (`[Assumption]`, OQ-P82). `null` (tidak
  /// berubah) bila item tanpa jam.
  static String? _endFor(SplitItem item, int minutes) {
    final ({int hour, int minute})? start = FloatingTime.parseTime(
      item.startTime,
    );
    if (start == null) {
      return null;
    }
    final int startMinutes = start.hour * 60 + start.minute;
    final int end = startMinutes + minutes;
    final int capped = end > _lastMinute ? _lastMinute : end;
    if (capped <= startMinutes) {
      return item.endTime;
    }
    return FloatingTime.formatTime(capped ~/ 60, capped % 60);
  }

  /// 23.59, menit terakhir dalam sehari.
  static const int _lastMinute = 23 * 60 + 59;

  static int _clamp(int value) {
    if (value < AppConstants.splitPortionMin) {
      return AppConstants.splitPortionMin;
    }
    if (value > AppConstants.splitTotalPercent) {
      return AppConstants.splitTotalPercent;
    }
    return value;
  }

  static List<SplitItem> _sorted(List<SplitItem> source) {
    final List<SplitItem> copy = List<SplitItem>.of(source)
      ..sort((SplitItem a, SplitItem b) => a.date.compareTo(b.date));
    return List<SplitItem>.unmodifiable(copy);
  }
}
