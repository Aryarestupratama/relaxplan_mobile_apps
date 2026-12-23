import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';

/// Kemampuan perangkat yang memengaruhi cara penjadwalan.
class ReminderCapabilities {
  const ReminderCapabilities({
    required this.exactAlarmsAllowed,
    required this.timezoneId,
  });

  /// Izin alarm tepat waktu aktif (ADR-P15). Izin ini opsional dan dapat
  /// dicabut kapan saja, jadi diperiksa pada setiap `replan()`.
  final bool exactAlarmsAllowed;

  /// ID zona waktu IANA perangkat, mis. `Asia/Jakarta`.
  final String timezoneId;
}

/// Satu notifikasi yang diminta dijadwalkan.
class ReminderRequest {
  const ReminderRequest({
    required this.notifId,
    required this.fireAt,
    required this.channel,
    required this.title,
    required this.body,
    required this.payload,
    required this.hideOnLockscreen,
    required this.exact,
    this.repeat,
  });

  /// Terisi: diulang sistem pada jam (dan hari atau tanggal) yang sama.
  final RepeatFreq? repeat;

  final int notifId;

  /// Waktu dinding lokal mengambang (RULE-P033).
  final DateTime fireAt;
  final ReminderChannel channel;
  final String title;
  final String body;

  /// Hanya ID (RULE-P045).
  final String payload;

  /// Pengaturan \"sembunyikan judul di layar kunci\" (RULE-P045).
  final bool hideOnLockscreen;

  /// `true`: alarm tepat waktu; `false`: tidak tepat (ADR-P15).
  final bool exact;
}

/// Pembatas tipis ke plugin notifikasi, supaya logika penjadwalan dapat
/// diuji tanpa perangkat. Satu-satunya implementasi produksi:
/// `LocalNotificationsPlatform`.
abstract interface class ReminderPlatform {
  /// Menyiapkan plugin, saluran, dan zona waktu. Aman dipanggil berulang.
  Future<void> initialize();

  Future<ReminderCapabilities> capabilities();

  /// Menjadwalkan [request]; menggantikan jadwal lama ber-ID sama. `false`
  /// bila waktunya sudah (hampir) lewat sehingga tidak dijadwalkan.
  Future<bool> schedule(ReminderRequest request);

  Future<void> cancel(int notifId);

  Future<void> cancelAll();

  /// Payload notifikasi yang diketuk selagi aplikasi berjalan.
  Stream<String> get taps;

  /// Payload notifikasi yang membuka aplikasi dari keadaan mati; hanya
  /// diberikan sekali per proses.
  Future<String?> takeLaunchPayload();
}
