import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_state.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';

/// Pemilik alur izin pengingat (FR-P011, RULE-P041, RULE-P074): membaca
/// izin, meminta atas aksi pengguna, dan membuka pengaturan sistem.
///
/// Tidak pernah meminta izin sendiri; setiap permintaan berasal dari tombol
/// yang tampil setelah penjelasan. Penolakan bukan galat: kartu penjelasan
/// dan jalur pengaturan yang ditampilkan layar.
class ReminderSetupController extends Notifier<ReminderSetupState> {
  @override
  ReminderSetupState build() {
    // Dibaca setelah build agar `state` sudah tersedia.
    unawaited(Future<void>.microtask(refresh));
    return ReminderSetupState(
      notificationAsked: ref.read(setupPreferencesProvider).notificationAsked,
    );
  }

  /// Membaca ulang izin (saat layar dibuka dan saat aplikasi kembali ke
  /// depan dari pengaturan sistem). Gagal baca membiarkan keadaan lama.
  Future<void> refresh() async {
    try {
      final ReminderPermissionStatus status = await ref
          .read(reminderPermissionsProvider)
          .read();
      state = state.copyWith(status: status);
    } on Object {
      // Keadaan lama dipertahankan; tanpa log (RULE-P040).
    }
  }

  /// Dialog izin notifikasi. Setelahnya penolakan diarahkan ke pengaturan
  /// sistem, bukan dialog kedua `[Assumption]`.
  Future<void> requestNotifications() async {
    if (state.busy) {
      return;
    }
    state = state.copyWith(busy: true, openFailed: false);
    try {
      await ref.read(reminderPermissionsProvider).requestNotifications();
      await ref.read(setupPreferencesProvider).markNotificationAsked();
      state = state.copyWith(notificationAsked: true);
    } on Object {
      // Dialog tidak dapat ditampilkan; status dibaca ulang di bawah.
    }
    await _afterPermissionChange();
  }

  Future<void> openNotificationSettings() async {
    final bool opened = await _try(
      ref.read(reminderPermissionsProvider).openNotificationSettings,
    );
    state = state.copyWith(openFailed: !opened);
  }

  /// Halaman "Alarm dan pengingat". Hasil dibaca dari status setelah
  /// pengguna kembali.
  Future<void> requestExactAlarms() async {
    if (state.busy) {
      return;
    }
    state = state.copyWith(busy: true, openFailed: false);
    try {
      await ref.read(reminderPermissionsProvider).requestExactAlarms();
    } on Object {
      // Halaman tidak dapat dibuka; status dibaca ulang di bawah.
    }
    await _afterPermissionChange();
  }

  /// Daftar pengecualian baterai; bila tidak ada di perangkat, info aplikasi.
  Future<void> openBatterySettings() async {
    final SystemSettingsLauncher launcher = ref.read(
      systemSettingsLauncherProvider,
    );
    bool opened = await _try(launcher.openBatterySettings);
    if (!opened) {
      opened = await _try(launcher.openAppDetails);
    }
    state = state.copyWith(openFailed: !opened);
  }

  Future<void> openAppDetails() async {
    final bool opened = await _try(
      ref.read(systemSettingsLauncherProvider).openAppDetails,
    );
    state = state.copyWith(openFailed: !opened);
  }

  Future<bool> _try(Future<bool> Function() action) async {
    try {
      return await action();
    } on Object {
      return false;
    }
  }

  /// Izin berubah: baca ulang dan minta jadwal dihitung ulang, karena mode
  /// tepat atau tidak ikut menentukan jadwal (ADR-P15).
  Future<void> _afterPermissionChange() async {
    await refresh();
    ref.read(reminderReplanRequestProvider)();
    state = state.copyWith(busy: false);
  }
}

final NotifierProvider<ReminderSetupController, ReminderSetupState>
reminderSetupControllerProvider =
    NotifierProvider<ReminderSetupController, ReminderSetupState>(
      ReminderSetupController.new,
    );

/// Kartu pengingat di Beranda ditutup untuk sisa sesi proses ini.
class ReminderHintDismissed extends Notifier<bool> {
  @override
  bool build() => false;

  void dismiss() => state = true;
}

final NotifierProvider<ReminderHintDismissed, bool>
reminderHintDismissedProvider = NotifierProvider<ReminderHintDismissed, bool>(
  ReminderHintDismissed.new,
);

/// Kartu pengingat di Beranda tampil bila notifikasi mati, Penyiapan sudah
/// selesai atau dilewati, dan kartu belum ditutup. Urutan pemeriksaan
/// menjaga Beranda tidak membaca penanda saat izin masih terbaca baik.
final Provider<bool> reminderHintVisibleProvider = Provider<bool>((ref) {
  final bool off = ref.watch(
    reminderSetupControllerProvider.select((state) => state.notificationsOff),
  );
  if (!off || ref.watch(setupPendingProvider)) {
    return false;
  }
  return !ref.watch(reminderHintDismissedProvider);
});
