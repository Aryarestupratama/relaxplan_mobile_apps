/// Nilai `kind` sesi Pomodoro (ENT-P07).
abstract final class FocusKind {
  static const String focus = 'focus';
  static const String shortBreak = 'short_break';
  static const String longBreak = 'long_break';

  static const List<String> all = <String>[focus, shortBreak, longBreak];
}
