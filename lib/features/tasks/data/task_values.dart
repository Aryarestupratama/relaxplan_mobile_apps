/// Nilai prioritas tugas (ENT-P03).
abstract final class TaskPriority {
  static const int high = 1;
  static const int medium = 2;
  static const int low = 3;
}

/// Nilai status tugas (ENT-P03).
abstract final class TaskStatus {
  static const int todo = 0;
  static const int doing = 1;
  static const int done = 2;
}

/// Nilai `source` tugas.
abstract final class TaskSource {
  static const String manual = 'manual';
  static const String ai = 'ai';
}
