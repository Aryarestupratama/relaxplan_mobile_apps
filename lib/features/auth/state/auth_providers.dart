import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/attachments/state/attachment_file_providers.dart';
import 'package:relaxplan/features/auth/data/auth_repository.dart';
import 'package:relaxplan/features/auth/data/profile_storage.dart';
import 'package:relaxplan/features/auth/data/secure_profile_storage.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_providers.dart';

/// Penyimpanan ringkasan akun (Keystore). Di-override pada pengujian.
final Provider<ProfileStorage> profileStorageProvider =
    Provider<ProfileStorage>((ref) => const SecureProfileStorage());

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>(
      (ref) => AuthRepository(ref.watch(apiClientProvider)),
    );

/// Menghapus seluruh data lokal akun (tugas, antrean, pengaturan, berkas
/// lampiran). Dipakai
/// saat keluar dan saat sesi berakhir (Architecture 6.5). Di-override pada
/// pengujian.
final Provider<Future<void> Function()> localDataWiperProvider =
    Provider<Future<void> Function()>(
      (ref) => () async {
        await ref.read(appDatabaseProvider).clearAllData();
        // Judul tugas di Pencarian terakhir tidak boleh terbawa ke akun lain.
        await ref
            .read(sharedPreferencesProvider)
            .remove(AppConstants.prefRecentSearches);
        // Berkas lampiran milik akun lama tidak boleh terbawa ke akun lain.
        try {
          await ref.read(attachmentFileStoreProvider).clearAll();
        } on Exception {
          // Berkas yang tersisa dibersihkan sebagai yatim pada sinkron
          // berikutnya (`AttachmentUploader`); keluar akun tidak ditahan.
        }
      },
    );

/// Membatalkan semua pengingat terjadwal saat keluar akun atau sesi berakhir
/// (Architecture 6.5, RULE-P072). Di-override pada pengujian.
///
/// Sesi fokus yang sedang berjalan ikut dibuang: notifikasi akhirnya sudah
/// dibatalkan oleh `cancelAll`, dan sesinya tidak boleh terbawa ke akun lain.
/// Penanda "sudah ditanya" dialog jam tidur (TASK-P078) ikut dibuang.
final Provider<Future<void> Function()> reminderCancellerProvider =
    Provider<Future<void> Function()>(
      (ref) => () async {
        try {
          await ref.read(reminderSchedulerProvider).cancelAll();
        } finally {
          try {
            await ref.read(focusActiveStoreProvider).clear();
          } finally {
            // Penanda dialog jam tidur tidak boleh terbawa ke akun lain.
            await ref.read(sleepPromptStoreProvider).clear();
          }
        }
      },
    );
