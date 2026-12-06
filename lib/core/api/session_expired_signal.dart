import 'dart:async';

/// Sinyal bahwa token ditolak server (401) dan sudah dihapus.
///
/// Pendengar (router, pada TASK-P021) mengarahkan pengguna ke Masuk
/// (RULE-P039). Tidak membawa data apa pun.
class SessionExpiredSignal {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
