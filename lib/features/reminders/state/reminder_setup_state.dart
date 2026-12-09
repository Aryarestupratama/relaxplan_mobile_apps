import 'package:relaxplan/core/notifications/reminder_permissions.dart';

/// Keadaan layar Penyiapan dan kartu pengingat di Beranda.
class ReminderSetupState {
  const ReminderSetupState({
    this.status,
    this.notificationAsked = false,
    this.busy = false,
    this.openFailed = false,
  });

  /// `null` sampai izin pertama kali terbaca.
  final ReminderPermissionStatus? status;

  /// Dialog izin notifikasi pernah ditampilkan; penolakan berikutnya
  /// diarahkan ke pengaturan sistem.
  final bool notificationAsked;

  /// Sebuah permintaan izin sedang berjalan; tombol dinonaktifkan.
  final bool busy;

  /// Layar pengaturan sistem terakhir tidak dapat dibuka.
  final bool openFailed;

  /// `true` hanya bila sudah terbaca dan notifikasi mati.
  bool get notificationsOff {
    final ReminderPermissionStatus? current = status;
    return current != null && !current.notificationsEnabled;
  }

  ReminderSetupState copyWith({
    ReminderPermissionStatus? status,
    bool? notificationAsked,
    bool? busy,
    bool? openFailed,
  }) {
    return ReminderSetupState(
      status: status ?? this.status,
      notificationAsked: notificationAsked ?? this.notificationAsked,
      busy: busy ?? this.busy,
      openFailed: openFailed ?? this.openFailed,
    );
  }
}
