import 'package:relaxplan/core/time/floating_time.dart';

/// Definisi "hari" tampilan dan keterlambatan tenggat (FR-P009, RULE-P033).
///
/// "Hari" tampilan baru berganti pada [dayStartHour] (bawaan 04.00), jadi
/// pukul 01.00 masih dihitung hari sebelumnya. Kelas ini murni: jam sistem
/// diberikan pemanggil sebagai `now` (waktu lokal perangkat).
class DayClock {
  const DayClock({required this.dayStartHour});

  /// Jam awal hari, 0 sampai 23.
  final int dayStartHour;

  /// Tanggal `YYYY-MM-DD` dari "hari" tampilan yang berlaku pada [now].
  String displayDate(DateTime now) {
    return FloatingTime.formatDate(now.subtract(Duration(hours: dayStartHour)));
  }

  /// Tenggat sudah terlewat pada [now]?
  ///
  /// Tanpa jam: terlewat setelah "hari" tenggat berakhir (hari tampilan
  /// sudah lebih besar dari [dueDate]). Dengan jam: terlewat setelah jam
  /// itu lewat pada jam dinding. Tanggal tak valid dianggap tidak terlewat.
  bool isOverdue({
    required String dueDate,
    String? dueTime,
    required DateTime now,
  }) {
    final DateTime? date = FloatingTime.parseDate(dueDate);
    if (date == null) {
      return false;
    }
    final ({int hour, int minute})? time = FloatingTime.parseTime(dueTime);
    if (time == null) {
      return displayDate(now).compareTo(dueDate) > 0;
    }
    final DateTime due = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    return now.isAfter(due);
  }

  /// Jumlah hari tampilan sejak [dueDate]; 0 bila masih hari yang sama
  /// (mis. jam tenggat hari ini sudah lewat), negatif bila belum tiba.
  int daysLate({required String dueDate, required DateTime now}) {
    return FloatingTime.daysBetween(dueDate, displayDate(now)) ?? 0;
  }
}
