import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_config.dart';

/// Konfigurasi aktif. Wajib di-override di `bootstrap` sebelum dipakai.
final Provider<AppConfig> appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('appConfigProvider harus di-override di bootstrap.');
});
