import 'package:relaxplan/core/router/app_routes.dart';

/// Tampilan tab Jadwal (SCR-P26): Minggu (SCR-P24), Bulan (SCR-P25), dan
/// Daftar tugas (SCR-P12).
enum ScheduleView {
  week(AppRoutes.viewWeek),
  month(AppRoutes.viewMonth),
  list(AppRoutes.viewList);

  const ScheduleView(this.query);

  /// Nilai parameter kueri `view` pada rute.
  final String query;

  /// Tampilan untuk parameter kueri; kosong atau tak dikenal memberi
  /// [week] (bawaan).
  static ScheduleView fromQuery(String? value) {
    for (final ScheduleView view in ScheduleView.values) {
      if (view.query == value) {
        return view;
      }
    }
    return ScheduleView.week;
  }

  /// Seperti [fromQuery], tetapi parameter yang kosong memberi null: tab
  /// Jadwal lalu mengikuti "Tampilan jadwal" di Pengaturan (TASK-P135).
  static ScheduleView? fromQueryOrNull(String? value) {
    return value == null ? null : fromQuery(value);
  }
}
