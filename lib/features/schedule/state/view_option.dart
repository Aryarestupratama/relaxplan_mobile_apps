import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';

/// Pilihan di sheet "Pilih tampilan" (SCR-P26, mockup 16). Berbeda dari
/// [ScheduleView]: "Jadwal" mencakup Minggu dan Bulan (yang berganti lewat
/// "Minggu | Bulan"), sedangkan Eisenhower dan Kanban adalah layar sendiri.
enum ViewOption {
  list(available: true),
  schedule(available: true),
  eisenhower(available: true),
  kanban(available: true);

  const ViewOption({required this.available});

  /// Salah bila tampilannya belum dibangun; pilihan itu tampil tetapi tidak
  /// dapat dipilih.
  final bool available;

  /// Pilihan yang sedang aktif untuk [view]: Minggu dan Bulan = Jadwal.
  static ViewOption of(ScheduleView view) {
    return view == ScheduleView.list ? ViewOption.list : ViewOption.schedule;
  }

  /// Tampilan yang dipakai setelah pilihan ini diterapkan dari [current].
  /// Jadwal dari Daftar membuka Minggu; Jadwal dari Minggu atau Bulan tetap
  /// di tampilan itu. Null bila pilihan belum tersedia.
  ScheduleView? resolve(ScheduleView current) {
    switch (this) {
      case ViewOption.list:
        return ScheduleView.list;
      case ViewOption.schedule:
        return current == ScheduleView.list ? ScheduleView.week : current;
      case ViewOption.eisenhower:
      case ViewOption.kanban:
        return null;
    }
  }

  /// Pilihan di sheet Tampilan Jadwal di Pengaturan (TASK-P135): tanpa
  /// Daftar, karena tab Jadwal tidak dibuka di daftar tugas.
  static const List<ViewOption> defaultChoices = <ViewOption>[
    ViewOption.schedule,
    ViewOption.eisenhower,
    ViewOption.kanban,
  ];

  /// Nilai `default_view` untuk pilihan ini; null untuk Daftar.
  String? get defaultViewValue {
    switch (this) {
      case ViewOption.schedule:
        return SettingsChoices.viewSchedule;
      case ViewOption.eisenhower:
        return SettingsChoices.viewMatrix;
      case ViewOption.kanban:
        return SettingsChoices.viewKanban;
      case ViewOption.list:
        return null;
    }
  }

  /// Pilihan untuk nilai `default_view`; nilai lama `list`, kosong, atau tak
  /// dikenal menjadi [schedule].
  static ViewOption fromDefaultView(String? value) {
    switch (SettingsChoices.normalizeDefaultView(value)) {
      case SettingsChoices.viewMatrix:
        return ViewOption.eisenhower;
      case SettingsChoices.viewKanban:
        return ViewOption.kanban;
      default:
        return ViewOption.schedule;
    }
  }
}
