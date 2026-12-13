import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';

/// Satu notifikasi di Kotak Notifikasi (Schema ENT-L04), bentuk murni tanpa
/// ketergantungan basis data. Semua waktu adalah waktu lokal mengambang
/// (RULE-P033).
class InboxItem {
  const InboxItem({
    required this.id,
    required this.reminderKey,
    required this.kind,
    required this.title,
    required this.body,
    required this.payload,
    required this.firedAt,
    required this.isRead,
    this.snoozedUntil,
  });

  final String id;
  final String reminderKey;

  /// Id saluran: `deadline`, `sleep`, atau `sleep_affirmation`.
  final String kind;
  final String title;
  final String body;

  /// Hanya ID (RULE-P045).
  final String payload;
  final DateTime firedAt;
  final bool isRead;
  final DateTime? snoozedUntil;

  /// ID tugas dari [payload]; null untuk pengingat tidur.
  String? get taskId => ReminderPayload.taskIdOf(payload);

  ReminderChannel? get channel => ReminderChannel.fromId(kind);

  /// Pengingat tidur dan pesan tengah tidur; layar yang memuatnya wajib
  /// membawa catatan gaya hidup (RULE-P046).
  bool get isSleep =>
      channel == ReminderChannel.sleep ||
      channel == ReminderChannel.sleepAffirmation;

  /// Sedang ditunda: belum berbunyi lagi pada [now].
  bool isSnoozed(DateTime now) {
    final DateTime? until = snoozedUntil;
    return until != null && until.isAfter(now);
  }

  /// Waktu yang ditampilkan dan dipakai mengurutkan: waktu berbunyi lagi
  /// bila penundaan sudah lewat, selain itu waktu asalnya.
  DateTime effectiveAt(DateTime now) {
    final DateTime? until = snoozedUntil;
    if (until != null && !until.isAfter(now)) {
      return until;
    }
    return firedAt;
  }

  /// Belum dibaca; item yang sedang ditunda tidak menandai apa pun.
  bool isUnread(DateTime now) => !isRead && !isSnoozed(now);

  InboxItem copyWith({bool? isRead, DateTime? snoozedUntil}) {
    return InboxItem(
      id: id,
      reminderKey: reminderKey,
      kind: kind,
      title: title,
      body: body,
      payload: payload,
      firedAt: firedAt,
      isRead: isRead ?? this.isRead,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
    );
  }

  /// Yang tampil di Kotak Notifikasi pada [now]: pengingat yang waktunya
  /// sudah lewat, terbaru lebih dulu. Pengingat yang masih menunggu
  /// (waktunya belum tiba) tidak tampil.
  static List<InboxItem> visible(Iterable<InboxItem> items, DateTime now) {
    final List<InboxItem> shown = <InboxItem>[
      for (final InboxItem item in items)
        if (!item.firedAt.isAfter(now)) item,
    ];
    shown.sort((InboxItem a, InboxItem b) {
      final int byTime = b.effectiveAt(now).compareTo(a.effectiveAt(now));
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
    return shown;
  }

  /// Jumlah item belum dibaca pada [now].
  static int unreadCount(Iterable<InboxItem> items, DateTime now) {
    int count = 0;
    for (final InboxItem item in items) {
      if (!item.firedAt.isAfter(now) && item.isUnread(now)) {
        count++;
      }
    }
    return count;
  }
}
