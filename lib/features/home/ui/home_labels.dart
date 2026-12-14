import 'package:intl/intl.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Teks tampilan Beranda. Fungsi murni; butuh data tanggal bahasa
/// Indonesia yang sudah diinisialisasi (`initializeDateFormatting('id')`
/// di `bootstrap`).
abstract final class HomeLabels {
  static const String _locale = 'id';

  /// Tanggal "hari" tampilan untuk keterangan kecil di atas sapaan, mis.
  /// "Minggu, 6 Desember". Mengembalikan [displayDate] apa adanya bila tidak
  /// valid.
  static String dateCaption(String displayDate) {
    final DateTime? date = FloatingTime.parseDate(displayDate);
    if (date == null) {
      return displayDate;
    }
    return DateFormat('EEEE, d MMMM', _locale).format(date);
  }

  /// Satu kalimat di kartu progres. Tidak menghakimi dan tanpa streak
  /// (RULE-P046).
  static String affirmation({required int done, required int total}) {
    if (total == 0) {
      return AppTexts.homeAffirmationCalm;
    }
    if (total > 0 && done >= total) {
      return AppTexts.homeAffirmationAllDone;
    }
    return done == 0
        ? AppTexts.homeAffirmationStart
        : AppTexts.homeAffirmationProgress;
  }

  /// Teks kosong untuk satu tab status pada daftar hari ini.
  static String tabEmpty(int status) {
    switch (status) {
      case TaskStatus.doing:
        return AppTexts.homeTabEmptyDoing;
      case TaskStatus.done:
        return AppTexts.homeTabEmptyDone;
      default:
        return AppTexts.homeTabEmptyTodo;
    }
  }
}
