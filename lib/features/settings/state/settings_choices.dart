import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/reminder_offsets.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Logika murni pilihan pengaturan (TASK-P053): selisih pengingat dan jam
/// awal hari. Tanpa akses basis data atau widget.
abstract final class SettingsChoices {
  /// Pilihan bawaan selisih pengingat (menit sebelum tenggat, FR-P010).
  static const List<int> offsetPresets = <int>[1440, 60, 0];

  /// Jam awal hari yang diterima server (Schema ENT-P05: 0..6).
  static const int dayStartMin = 0;
  static const int dayStartMax = 6;

  static List<int> get dayStartHours => <int>[
    for (int h = dayStartMin; h <= dayStartMax; h++) h,
  ];

  /// Selisih yang berlaku dari isi pengaturan (unik, terbesar dahulu).
  static List<int> currentOffsets(String text) => ReminderOffsets.parse(text);

  /// Pilihan yang ditampilkan di sheet: pilihan bawaan ditambah selisih lain
  /// yang sudah ada di pengaturan (mis. dari perangkat lain), supaya tidak
  /// hilang diam-diam saat disimpan. Terbesar dahulu.
  static List<int> offsetOptions(String text) {
    final Set<int> all = <int>{...offsetPresets, ...currentOffsets(text)};
    return all.toList()..sort((a, b) => b.compareTo(a));
  }

  /// Isi `reminder_offsets` dari [selected]: terbesar dahulu, dipisah koma.
  /// Kosong berarti tanpa pengingat (server menerima teks kosong).
  static String serializeOffsets(Set<int> selected) {
    final List<int> sorted = selected.toList()..sort((a, b) => b.compareTo(a));
    return sorted.join(',');
  }

  /// Label satu selisih: "Saat tenggat", "1 hari sebelum", "1 jam sebelum",
  /// atau "N menit sebelum".
  static String offsetLabel(int minutes) {
    if (minutes == 0) {
      return AppTexts.settingsOffsetAtDue;
    }
    if (minutes % AppConstants.minutesPerDay == 0) {
      return AppTexts.settingsOffsetDays(minutes ~/ AppConstants.minutesPerDay);
    }
    if (minutes % 60 == 0) {
      return AppTexts.settingsOffsetHours(minutes ~/ 60);
    }
    return AppTexts.settingsOffsetMinutes(minutes);
  }

  /// Ringkasan di baris pengaturan, mis. "1 hari sebelum, 1 jam sebelum".
  static String offsetsSummary(String text) {
    final List<int> offsets = currentOffsets(text);
    if (offsets.isEmpty) {
      return AppTexts.settingsOffsetsNone;
    }
    return offsets.map(offsetLabel).join(', ');
  }
}
