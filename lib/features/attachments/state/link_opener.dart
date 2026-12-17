import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Membuka tautan di browser, di luar aplikasi (dialog Buka tautan). Dipisah
/// agar pengujian tidak memanggil plugin.
abstract class LinkOpener {
  /// True bila ada aplikasi yang membukanya. Hanya http dan https.
  Future<bool> open(Uri uri);
}

class SystemLinkOpener implements LinkOpener {
  const SystemLinkOpener();

  @override
  Future<bool> open(Uri uri) async {
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return false;
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

final Provider<LinkOpener> linkOpenerProvider = Provider<LinkOpener>(
  (ref) => const SystemLinkOpener(),
);
