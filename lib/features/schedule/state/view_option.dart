import 'package:relaxplan/features/schedule/state/schedule_view.dart';

/// Pilihan di sheet "Pilih tampilan" (SCR-P26, mockup 16). Berbeda dari
/// [ScheduleView]: "Jadwal" mencakup Minggu dan Bulan (yang berganti lewat
/// "Minggu | Bulan"), dan Eisenhower serta Kanban baru ada di Fase 4.
enum ViewOption {
  list(available: true),
  schedule(available: true),
  eisenhower(available: false),
  kanban(available: false);

  const ViewOption({required this.available});

  /// Salah bila tampilannya belum dibangun (Fase 4); pilihan itu tampil
  /// tetapi tidak dapat dipilih.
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
}
