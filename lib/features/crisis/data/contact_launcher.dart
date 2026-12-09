import 'package:android_intent_plus/android_intent.dart';

/// Membuka aplikasi telepon atau peramban untuk sebuah kontak bantuan.
abstract interface class ContactLauncher {
  /// Membuka layar panggil berisi nomor; pengguna sendiri yang menekan
  /// tombol panggil. `false` bila tidak ada aplikasi telepon.
  Future<bool> dial(String telUri);

  /// `false` bila tidak ada aplikasi yang bisa membuka tautan.
  Future<bool> openWeb(String url);
}

/// Implementasi dengan `android_intent_plus`. `ACTION_DIAL` tidak
/// membutuhkan izin telepon (RULE-P041).
class AndroidContactLauncher implements ContactLauncher {
  const AndroidContactLauncher();

  static const String _dialAction = 'android.intent.action.DIAL';
  static const String _viewAction = 'android.intent.action.VIEW';

  @override
  Future<bool> dial(String telUri) =>
      _launch(AndroidIntent(action: _dialAction, data: telUri));

  @override
  Future<bool> openWeb(String url) =>
      _launch(AndroidIntent(action: _viewAction, data: url));

  Future<bool> _launch(AndroidIntent intent) async {
    try {
      await intent.launch();
      return true;
    } on Object {
      // Pemanggil menampilkan petunjuk manual.
      return false;
    }
  }
}
