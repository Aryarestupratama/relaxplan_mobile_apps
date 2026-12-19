import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

/// Tema warna yang dipakai aplikasi (FR-P036, OQ-P137).
///
/// Dibaca dari `user_settings.theme` lokal, jadi tetap jalan saat offline.
/// Belum masuk atau sudah keluar akun (Onboarding, Masuk, Daftar): Lavender.
/// Selama sesi masih dibaca dari penyimpanan, tema mengikuti baris lokal
/// supaya tidak berkedip ke Lavender saat membuka aplikasi. Kolom kosong atau
/// tak dikenal menjadi Lavender. Di perangkat baru, tema berganti saat sinkron
/// pertama menulis nilai dari server ke baris lokal.
final Provider<RbThemeId> activeThemeProvider = Provider<RbThemeId>((ref) {
  final SessionState session = ref.watch(sessionControllerProvider);
  if (session is SignedOut) {
    return RbThemeId.lavender;
  }
  final SettingsRow? row = ref.watch(settingsProvider).value;
  return RbThemeId.fromId(row?.theme);
});
