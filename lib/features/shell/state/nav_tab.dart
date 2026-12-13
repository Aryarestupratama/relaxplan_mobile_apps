import 'package:relaxplan/core/router/app_routes.dart';

/// Tab pada navigasi bawah (CMP-P06, OQ-DP2). Urutan enum = urutan tampil
/// (tombol "+" ada di antara [schedule] dan [focus]).
enum NavTab {
  home(AppRoutes.home),
  schedule(AppRoutes.tasks),
  focus(AppRoutes.focus),
  notes(AppRoutes.notes);

  const NavTab(this.path);

  /// Rute tujuan tab.
  final String path;

  /// Tab untuk [location] (hanya bagian jalur, tanpa kueri); null bila
  /// bukan salah satu tab, mis. Detail tugas.
  static NavTab? fromPath(String location) {
    for (final NavTab tab in NavTab.values) {
      if (tab.path == location) {
        return tab;
      }
    }
    return null;
  }
}
