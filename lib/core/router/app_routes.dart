/// Daftar jalur navigasi.
abstract final class AppRoutes {
  static const String home = '/';
  static const String tasks = '/tasks';

  /// Nama parameter kueri untuk memfilter layar Tugas menurut kategori.
  static const String categoryQuery = 'category';

  /// Layar Tugas; [categoryId] membatasi daftar pada satu kategori.
  static String tasksPath({String? categoryId}) {
    if (categoryId == null) {
      return tasks;
    }
    return Uri(
      path: tasks,
      queryParameters: <String, String>{categoryQuery: categoryId},
    ).toString();
  }

  /// Detail tugas (SCR-P11); parameter jalur `id` adalah ID tugas.
  static const String taskDetail = '/tasks/:id';

  static String taskDetailPath(String id) =>
      '/tasks/${Uri.encodeComponent(id)}';
}
