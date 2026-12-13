import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_hash.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Cap waktu lokal mengambang untuk kolom `fired_at` dan `snoozed_until`
/// (Schema ENT-L04, RULE-P033): `YYYY-MM-DDTHH:mm:ss`, tanpa zona dan tanpa
/// pecahan detik, sehingga urutan teks sama dengan urutan waktu.
abstract final class InboxStamp {
  static String format(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    final String year = value.year.toString().padLeft(4, '0');
    return '$year-${two(value.month)}-${two(value.day)}T'
        '${two(value.hour)}:${two(value.minute)}:${two(value.second)}';
  }

  /// Mengurai cap waktu sebagai waktu lokal; null bila bentuknya salah.
  static DateTime? parse(String? value) {
    if (value == null) {
      return null;
    }
    final DateTime? parsed = DateTime.tryParse(value);
    if (parsed == null || parsed.isUtc) {
      return null;
    }
    return parsed;
  }

  /// ID baris Kotak Notifikasi: kunci pengingat + waktu tembaknya.
  static String entryId(String reminderKey, DateTime fireAt) {
    return '$reminderKey@${format(fireAt)}';
  }
}

/// Satu pengingat yang baru dijadwalkan, untuk dicatat di Kotak Notifikasi.
class InboxEntryDraft {
  const InboxEntryDraft({
    required this.reminderKey,
    required this.fireAt,
    required this.channel,
    required this.title,
    required this.body,
    required this.payload,
  });

  final String reminderKey;
  final DateTime fireAt;
  final ReminderChannel channel;
  final String title;
  final String body;

  /// Hanya ID (RULE-P045).
  final String payload;

  String get id => InboxStamp.entryId(reminderKey, fireAt);
}

/// Pengingat yang ditunda dan belum berbunyi lagi.
class PendingSnooze {
  const PendingSnooze({
    required this.id,
    required this.until,
    required this.channel,
    required this.title,
    required this.body,
    required this.payload,
  });

  /// ID baris Kotak Notifikasi.
  final String id;
  final DateTime until;
  final ReminderChannel channel;
  final String title;
  final String body;
  final String payload;

  /// ID notifikasi sistem untuk penundaan ini. Diturunkan stabil dari [id]
  /// supaya menunda lagi menggantikan alarm lama dan dapat dibatalkan.
  /// Tabrakan dengan ID pengingat terjadwal (hash 31 bit) diabaikan
  /// `[Assumption]`.
  int get notifId => ReminderHash.notificationId('snooze:$id');

  /// ID tugas dari [payload]; null untuk pengingat tidur.
  String? get taskId => ReminderPayload.taskIdOf(payload);

  /// Permintaan jadwal ke sistem. Bila [hide] aktif, judul tugas diganti
  /// teks netral seperti pada `ReminderPlanner` (RULE-P045).
  ReminderRequest toRequest({required bool hide, required bool exact}) {
    return ReminderRequest(
      notifId: notifId,
      fireAt: until,
      channel: channel,
      title: hide && taskId != null ? AppTexts.reminderTitleHidden : title,
      body: body,
      payload: payload,
      hideOnLockscreen: hide,
      exact: exact,
    );
  }
}

/// Riwayat pengingat lokal (Kotak Notifikasi, FR-P027, Schema ENT-L04).
/// `ReminderScheduler` mencatat pengingat yang ia jadwalkan; implementasi
/// produksi: `InboxRepository` (Drift).
///
/// Tidak pernah mencatat saat notifikasi berbunyi: aplikasi tidak punya
/// proses latar belakang (RULE-P032). Baris baru tampil setelah waktu
/// tembaknya lewat.
abstract interface class ReminderInbox {
  /// Mencatat [entries] (ID sama diperbarui isinya tanpa mengubah status
  /// baca dan tunda). Baris lama ber-kunci sama yang belum waktunya
  /// (`fired_at` setelah [now]) dan berbeda waktu tembak ikut dibuang.
  Future<void> record(List<InboxEntryDraft> entries, {required DateTime now});

  /// Membuang baris milik [reminderKeys] yang belum waktunya; yang sudah
  /// berbunyi tetap sebagai riwayat.
  Future<void> discardPending(
    Iterable<String> reminderKeys, {
    required DateTime now,
  });

  /// Membuang riwayat lebih lama dari retensi (30 hari).
  Future<void> purge({required DateTime now});

  /// Penundaan yang belum berbunyi lagi.
  Future<List<PendingSnooze>> pendingSnoozes({required DateTime now});

  /// Mengosongkan penundaan [ids] (alarmnya sudah dibatalkan pemanggil).
  Future<void> clearSnoozes(Iterable<String> ids);
}
