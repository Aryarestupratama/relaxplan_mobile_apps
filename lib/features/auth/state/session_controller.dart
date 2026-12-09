import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/auth/data/auth_repository.dart';
import 'package:relaxplan/features/auth/data/auth_session_result.dart';
import 'package:relaxplan/features/auth/data/profile_storage.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/auth_providers.dart';
import 'package:relaxplan/features/auth/state/session_outcome.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';

/// Pemilik sesi akun: daftar, masuk, cek verifikasi, keluar, dan reaksi
/// terhadap 401 (RULE-P039).
///
/// Token dan ringkasan akun dibaca dari penyimpanan aman saat aplikasi
/// dibuka, tanpa jaringan, sehingga aplikasi tetap bisa dipakai offline.
/// Layar tidak memanggil API sendiri (RULE-P022): semua lewat sini.
class SessionController extends Notifier<SessionState> {
  /// Benar selama keluar sukarela atau hapus akun berjalan: sinyal 401 pada
  /// masa itu tidak boleh memunculkan pesan "sesi berakhir".
  bool _endingSession = false;
  bool _resetting = false;

  TokenStorage get _tokens => ref.read(tokenStorageProvider);
  ProfileStorage get _profiles => ref.read(profileStorageProvider);
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  static const ApiException _generic = ApiException(
    kind: ApiErrorKind.unknown,
    message: AppTexts.errorGeneric,
  );

  @override
  SessionState build() {
    final StreamSubscription<void> subscription = ref
        .watch(sessionExpiredSignalProvider)
        .stream
        .listen((_) => unawaited(_onSessionExpired()));
    ref.onDispose(() => unawaited(subscription.cancel()));
    unawaited(_restore());
    return const SessionLoading();
  }

  Future<void> _restore() async {
    final SessionState next;
    final String? token = await _tokens.read();
    if (token == null) {
      next = const SignedOut();
    } else {
      final SessionProfile? profile = await _profiles.read();
      if (profile == null) {
        // Token tanpa ringkasan akun (penyimpanan rusak): minta masuk ulang.
        await _clearCredentials();
        next = const SignedOut();
      } else {
        next = SignedIn(profile);
      }
    }
    if (ref.mounted) {
      state = next;
    }
  }

  /// Masuk (API-M002). `null` bila berhasil; router membawa pengguna ke
  /// Beranda atau ke Cek email.
  Future<ApiException?> signIn({
    required String email,
    required String password,
  }) {
    return _begin(
      () => _repository.login(email: email.trim(), password: password),
    );
  }

  /// Daftar (API-M001). Server mengirim email verifikasi.
  Future<ApiException?> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _begin(
      () => _repository.register(
        name: name.trim(),
        email: email.trim(),
        password: password,
      ),
    );
  }

  /// Minta tautan reset sandi (API-M004). Respons server selalu sama.
  Future<ApiException?> forgotPassword(String email) async {
    try {
      await _repository.forgotPassword(email: email.trim());
      return null;
    } on ApiException catch (error) {
      return error;
    } on Exception {
      return _generic;
    }
  }

  /// Memeriksa status verifikasi ke server (`GET /me`). Bila sudah
  /// terverifikasi, sesi diperbarui dan router membawa pengguna ke Beranda.
  Future<VerificationOutcome> checkVerification() async {
    try {
      final SessionProfile fresh = await _repository.fetchProfile();
      final SessionState current = state;
      if (current is! SignedIn || !fresh.emailVerified) {
        return const VerificationOutcome();
      }
      await _profiles.write(fresh);
      if (ref.mounted) {
        state = SignedIn(fresh);
      }
      return const VerificationOutcome(verified: true);
    } on ApiException catch (error) {
      return _failed(error);
    } on Exception {
      return const VerificationOutcome(error: _generic);
    }
  }

  /// Kirim ulang email verifikasi (API-M005).
  Future<VerificationOutcome> resendVerification() async {
    try {
      final ResendResult result = await _repository.resendVerification();
      if (result.emailVerified) {
        return await checkVerification();
      }
      final SessionState current = state;
      if (result.emailSent && current is SignedIn && current.mailNotSent) {
        state = SignedIn(current.profile);
      }
      return VerificationOutcome(sent: result.emailSent);
    } on ApiException catch (error) {
      return _failed(error);
    } on Exception {
      return const VerificationOutcome(error: _generic);
    }
  }

  /// Apakah ada perubahan lokal yang belum terkirim ke server. Dipakai
  /// untuk peringatan sebelum keluar (Architecture 6.5).
  Future<bool> hasUnsyncedChanges() async {
    final pending = await ref.read(outboxProvider).pending();
    return pending.isNotEmpty;
  }

  /// Akun dinonaktifkan server (terdeteksi saat sinkron): keluar dan hapus
  /// data lokal dengan pesan server, sama seperti saat `GET /me`.
  Future<void> handleInactiveAccount(String message) async {
    await _resetLocal(notice: message, force: true);
  }

  /// Keluar sukarela: cabut token di server (bila bisa), hapus data lokal,
  /// lalu kembali ke Masuk. `false` bila data lokal gagal dihapus; sesi
  /// tetap berjalan agar pengguna bisa mencoba lagi.
  Future<bool> signOut() async {
    _endingSession = true;
    try {
      try {
        await _repository.logout();
      } on ApiException {
        // Offline atau token sudah tidak sah: pengguna tetap keluar di
        // perangkat ini.
      }
      return await _resetLocal(force: false);
    } finally {
      _endingSession = false;
    }
  }

  /// Hapus akun (API-M017, FR-P003). `null` bila berhasil: data lokal dan
  /// kredensial dihapus dan router membawa pengguna ke Masuk dengan pesan
  /// "Akunmu sudah dihapus.". Galat dikembalikan agar layar menampilkannya
  /// (422 `password` di bawah kolom, `account` untuk admin terakhir).
  ///
  /// Tidak menyinkronkan lebih dulu: data pengguna memang dihapus. Setelah
  /// server menjawab 204, data lokal selalu dibersihkan (`force`), karena
  /// akunnya sudah tidak ada.
  Future<ApiException?> deleteAccount({required String password}) async {
    if (state is! SignedIn) {
      return _generic;
    }
    _endingSession = true;
    try {
      try {
        await _repository.deleteAccount(password: password);
      } on ApiException catch (error) {
        if (error.kind == ApiErrorKind.unauthenticated) {
          // Token sudah tidak sah (interceptor menghapusnya): keluar.
          await _resetLocal(notice: AppTexts.errorUnauthenticated, force: true);
        } else if (error.kind == ApiErrorKind.accountInactive) {
          await _resetLocal(notice: error.message, force: true);
        }
        return error;
      } on Exception {
        return _generic;
      }
      await _resetLocal(notice: AppTexts.deleteAccountDone, force: true);
      return null;
    } finally {
      _endingSession = false;
    }
  }

  Future<ApiException?> _begin(
    Future<AuthSessionResult> Function() call,
  ) async {
    try {
      final AuthSessionResult result = await call();
      await _tokens.write(result.token);
      try {
        await _profiles.write(result.profile);
      } on Exception {
        await _clearCredentials();
        return _generic;
      }
      if (ref.mounted) {
        state = SignedIn(result.profile, mailNotSent: !result.emailSent);
      }
      return null;
    } on ApiException catch (error) {
      return error;
    } on Exception {
      return _generic;
    }
  }

  Future<VerificationOutcome> _failed(ApiException error) async {
    if (error.kind == ApiErrorKind.accountInactive) {
      await _resetLocal(notice: error.message, force: true);
    }
    return VerificationOutcome(error: error);
  }

  Future<void> _onSessionExpired() async {
    if (_endingSession || state is! SignedIn) {
      return;
    }
    await _resetLocal(notice: AppTexts.errorUnauthenticated, force: true);
  }

  /// Menghapus data lokal dan kredensial lalu menandai keluar. [force]
  /// `true` (401, akun nonaktif) tetap keluar walau data lokal gagal
  /// dihapus; `false` (keluar sukarela) berhenti dan melaporkan kegagalan.
  Future<bool> _resetLocal({String? notice, required bool force}) async {
    if (_resetting) {
      return true;
    }
    _resetting = true;
    try {
      try {
        await ref.read(localDataWiperProvider)();
      } on Exception {
        if (!force) {
          return false;
        }
      }
      try {
        await ref.read(reminderCancellerProvider)();
      } on Exception {
        // Pengingat yang gagal dibatalkan tidak boleh menahan keluar akun;
        // tugasnya sudah terhapus, jadi pengingat tidak lagi berarti.
      }
      await _clearCredentials();
    } finally {
      _resetting = false;
    }
    if (ref.mounted) {
      state = SignedOut(notice: notice);
    }
    return true;
  }

  Future<void> _clearCredentials() async {
    try {
      await _tokens.clear();
    } on Exception {
      // Tetap lanjut membersihkan ringkasan akun.
    }
    try {
      await _profiles.clear();
    } on Exception {
      // Penyimpanan tidak terbaca; pengguna tetap diarahkan masuk ulang.
    }
  }
}

final NotifierProvider<SessionController, SessionState>
sessionControllerProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

/// Nama pengguna untuk sapaan; `null` bila belum masuk.
final Provider<String?> userDisplayNameProvider = Provider<String?>((ref) {
  final SessionState session = ref.watch(sessionControllerProvider);
  return session is SignedIn ? session.profile.name : null;
});
