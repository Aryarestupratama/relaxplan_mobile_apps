/// Keadaan izin yang memengaruhi pengingat (FR-P011).
class ReminderPermissionStatus {
  const ReminderPermissionStatus({
    required this.notificationsEnabled,
    required this.exactAlarmsAllowed,
  });

  /// Notifikasi aplikasi menyala (izin `POST_NOTIFICATIONS` di Android 13+,
  /// atau tidak dimatikan pengguna di Android lama).
  final bool notificationsEnabled;

  /// Izin alarm tepat waktu aktif. Opsional bagi pengguna (ADR-P15).
  final bool exactAlarmsAllowed;
}

/// Pembatas tipis ke izin notifikasi dan alarm tepat waktu, supaya alur
/// penyiapan dapat diuji tanpa perangkat. Satu-satunya implementasi
/// produksi: `LocalNotificationPermissions`.
///
/// Semua metode hanya dipanggil atas aksi pengguna setelah penjelasan
/// (RULE-P041, RULE-P074), kecuali [read].
abstract interface class ReminderPermissions {
  Future<ReminderPermissionStatus> read();

  /// Menampilkan dialog izin sistem. `true` bila notifikasi menyala setelahnya.
  /// Di Android 13+ dialog hanya muncul bila sistem masih mengizinkan
  /// meminta; bila tidak, hasilnya langsung `false`.
  Future<bool> requestNotifications();

  /// Membuka halaman "Alarm dan pengingat" untuk aplikasi ini dan menunggu
  /// pengguna kembali. `true` bila izin aktif setelahnya.
  Future<bool> requestExactAlarms();

  /// Membuka pengaturan notifikasi aplikasi di sistem. `false` bila tidak
  /// ada layar yang dapat dibuka.
  Future<bool> openNotificationSettings();
}

/// Membuka layar pengaturan sistem publik untuk panduan penghemat baterai
/// (FR-P011). Tidak meminta izin apa pun (RULE-P041).
abstract interface class SystemSettingsLauncher {
  /// Daftar pengecualian penghemat baterai. `false` bila tidak dapat dibuka.
  Future<bool> openBatterySettings();

  /// Halaman info aplikasi ini. `false` bila tidak dapat dibuka.
  Future<bool> openAppDetails();
}
