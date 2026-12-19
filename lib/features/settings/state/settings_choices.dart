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

  /// Batas dan langkah pengaturan Pomodoro; sama dengan validasi server
  /// (Schema ENT-P05: fokus 5..90, istirahat singkat 1..30, istirahat
  /// panjang 5..60, sesi per siklus 2..8).
  static const int focusMin = 5;
  static const int focusMax = 90;
  static const int focusStep = 5;
  static const int shortBreakMin = 1;
  static const int shortBreakMax = 30;
  static const int shortBreakStep = 1;
  static const int longBreakMin = 5;
  static const int longBreakMax = 60;
  static const int longBreakStep = 5;
  static const int cyclesMin = 2;
  static const int cyclesMax = 8;
  static const int cyclesStep = 1;

  /// Target tidur (menit); sama dengan validasi server (Schema ENT-P05:
  /// 240..720), digeser per setengah jam.
  static const int sleepTargetMin = 240;
  static const int sleepTargetMax = 720;
  static const int sleepTargetStep = 30;

  /// Nilai `theme` (FR-P036; Schema ENT-P05), urut seperti di layar Tema.
  static const List<String> themes = <String>[
    'lavender',
    'ungu',
    'mawar',
    'mint',
    'langit',
    'persik',
  ];

  /// Tema yang dipakai: kosong atau tak dikenal menjadi bawaan `lavender`.
  static String normalizeTheme(String? value) {
    if (value != null && themes.contains(value)) {
      return value;
    }
    return AppConstants.defaultTheme;
  }

  /// Nilai `priority_method` (FR-P040a; Schema ENT-P05).
  static const String priorityLevel = 'level';
  static const String priorityMatrix = 'matrix';

  /// Nilai `default_view` (Schema ENT-P05): tampilan yang terbuka pertama kali
  /// saat tab Jadwal dibuka. Bawaan `schedule` (Minggu). `list` hanya nilai
  /// lama: tidak ada di sheet Tampilan Jadwal dan diperlakukan sebagai
  /// `schedule`.
  static const String viewList = 'list';
  static const String viewSchedule = 'schedule';
  static const String viewMatrix = 'matrix';
  static const String viewKanban = 'kanban';

  /// Nilai `default_view` yang dipakai tampilan: `list`, kosong, atau tak
  /// dikenal menjadi `schedule`.
  static String normalizeDefaultView(String? value) {
    if (value == viewMatrix || value == viewKanban) {
      return value!;
    }
    return viewSchedule;
  }

  /// [value] digeser [delta], dibatasi [min]..[max].
  static int stepped(
    int value,
    int delta, {
    required int min,
    required int max,
  }) {
    final int next = value + delta;
    if (next < min) {
      return min;
    }
    if (next > max) {
      return max;
    }
    return next;
  }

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
