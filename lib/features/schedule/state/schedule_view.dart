import 'package:relaxplan/core/router/app_routes.dart';

/// Tampilan tab Jadwal (SCR-P26). Tampilan Bulan menyusul di TASK-P074.
enum ScheduleView {
  week(AppRoutes.viewWeek),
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
}
