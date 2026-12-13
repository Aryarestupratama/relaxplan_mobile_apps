import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/inbox_repository.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

/// Aksi pengguna atas Kotak Notifikasi untuk lapisan UI (FR-P027). Membungkus
/// [InboxRepository] dan alarm sistem (RULE-P022); kegagalan menjadi `false`
/// agar layar cukup menampilkan pesan umum tanpa isi galat
/// (RULE-P040).
class InboxActions {
  InboxActions({
    required this._repository,
    required this._platform,
    required this._hideTitle,
    required this._clock,
  });

  final InboxRepository _repository;
  final ReminderPlatform _platform;

  /// Pengaturan "sembunyikan judul di layar kunci" saat ini (RULE-P045).
  final Future<bool> Function() _hideTitle;
  final DateTime Function() _clock;

  /// Menandai [item] dibaca (saat dibuka).
  Future<bool> markRead(InboxItem item) {
    return _guard(() => _repository.markRead(item.id));
  }

  Future<bool> markAllRead() {
    return _guard(() => _repository.markAllRead(now: _clock()));
  }

  /// Membuang riwayat yang lebih tua dari 30 hari; dipanggil saat layar
  /// dibuka (pembuangan juga terjadi tiap penjadwalan ulang).
  Future<bool> purge() {
    return _guard(() => _repository.purge(now: _clock()));
  }

  /// Menunda [item]: alarm baru dijadwalkan lebih dulu, baru kemudian
  /// barisnya diperbarui, sehingga penundaan yang gagal tidak meninggalkan
  /// status yang menyesatkan. Mengembalikan waktu berbunyi lagi, atau null
  /// bila gagal.
  Future<DateTime?> snooze(InboxItem item, SnoozeOption option) async {
    try {
      final DateTime until = option.resolve(_clock());
      final PendingSnooze? pending = _pendingFor(item, until);
      if (pending == null || !await _schedule(pending)) {
        return null;
      }
      await _repository.setSnooze(item.id, until);
      return until;
    } on Object {
      return null;
    }
  }

  /// Menghapus [item]; alarm penundaannya (bila ada) dibatalkan.
  Future<bool> delete(InboxItem item) {
    return _guard(() async {
      final DateTime? until = item.snoozedUntil;
      if (until != null && item.isSnoozed(_clock())) {
        final PendingSnooze? pending = _pendingFor(item, until);
        if (pending != null) {
          await _platform.initialize();
          await _platform.cancel(pending.notifId);
        }
      }
      await _repository.delete(item.id);
    });
  }

  /// Membatalkan penghapusan: baris kembali apa adanya, dan penundaan yang
  /// masih berlaku dijadwalkan lagi.
  Future<bool> restore(InboxItem item) {
    return _guard(() async {
      await _repository.restore(item);
      final DateTime? until = item.snoozedUntil;
      if (until != null && item.isSnoozed(_clock())) {
        final PendingSnooze? pending = _pendingFor(item, until);
        if (pending != null) {
          await _schedule(pending);
        }
      }
    });
  }

  PendingSnooze? _pendingFor(InboxItem item, DateTime until) {
    final ReminderChannel? channel = item.channel;
    if (channel == null) {
      return null;
    }
    return PendingSnooze(
      id: item.id,
      until: until,
      channel: channel,
      title: item.title,
      body: item.body,
      payload: item.payload,
    );
  }

  /// Menjadwalkan [pending] ke sistem; `false` bila waktunya sudah lewat.
  Future<bool> _schedule(PendingSnooze pending) async {
    await _platform.initialize();
    final ReminderCapabilities caps = await _platform.capabilities();
    final bool hide = await _hideTitle();
    return _platform.schedule(
      pending.toRequest(hide: hide, exact: caps.exactAlarmsAllowed),
    );
  }

  Future<bool> _guard(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Object {
      return false;
    }
  }
}

/// Aksi Kotak Notifikasi. Di-override pada pengujian.
final Provider<InboxActions> inboxActionsProvider = Provider<InboxActions>((
  ref,
) {
  return InboxActions(
    repository: ref.watch(inboxRepositoryProvider),
    platform: ref.watch(reminderPlatformProvider),
    hideTitle: () async {
      final SettingsRow settings = await ref
          .read(settingsRepositoryProvider)
          .read();
      return settings.hideTitleOnLockscreen;
    },
    clock: ref.watch(clockProvider),
  );
});
