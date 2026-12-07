import 'package:relaxplan/features/auth/data/session_profile.dart';

/// Penyimpanan ringkasan akun (RULE-P031).
abstract interface class ProfileStorage {
  /// Ringkasan tersimpan, atau `null` bila belum ada, rusak, atau tidak
  /// terbaca.
  Future<SessionProfile?> read();

  Future<void> write(SessionProfile profile);

  Future<void> clear();
}
