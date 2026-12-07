/// Daftar jalur navigasi.
abstract final class AppRoutes {
  static const String home = '/';
  static const String tasks = '/tasks';

  /// Detail tugas (SCR-P11); parameter jalur `id` adalah ID tugas.
  static const String taskDetail = '/tasks/:id';

  static String taskDetailPath(String id) =>
      '/tasks/${Uri.encodeComponent(id)}';
}
