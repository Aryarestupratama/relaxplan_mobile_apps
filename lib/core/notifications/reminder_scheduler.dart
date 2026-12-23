import 'package:flutter/foundation.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_hash.dart';
import 'package:relaxplan/core/notifications/reminder_inbox.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_refresh_gate.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';

/// Mencocokkan jadwal yang diinginkan ([ReminderPlanner]) dengan yang sudah
/// dijadwalkan ke sistem, lalu membatalkan yang tidak perlu dan menjadwalkan
/// yang baru atau berubah (RULE-P070, RULE-P072, Architecture 6.3).
///
/// Tidak membaca basis data tugas sendiri: masukan datang dari
/// [loadInput]. Tidak pernah meminta izin (itu urusan TASK-P041).
///
/// Bila [inbox] diberikan (TASK-P079), setiap pengingat yang berhasil
/// dijadwalkan juga dicatat ke Kotak Notifikasi, pengingat yang dibatalkan
/// sebelum berbunyi dibuang dari sana, dan penundaan dari Kotak Notifikasi
/// dipulihkan atau dibatalkan bersama jadwal. Kegagalan [inbox] tidak
/// pernah menghentikan penjadwalan.
class ReminderScheduler {
  ReminderScheduler({
    required this._platform,
    required this._store,
    required this._loadInput,
    required this._clock,
    this._inbox,
    this._refreshGate,
  });

  final ReminderPlatform _platform;
  final ReminderStore _store;
  final Future<ReminderPlanInput> Function() _loadInput;
  final DateTime Function() _clock;
  final ReminderInbox? _inbox;
  final ReminderRefreshGate? _refreshGate;

  /// Sama dengan retensi Kotak Notifikasi.
  static const Duration _missedRetention = Duration(days: 30);

  Future<void>? _running;
  bool _again = false;
  bool _againForce = false;
  bool _refreshedOnce = false;
  String? _lastTimezone;

  /// Menghitung ulang jadwal. Panggilan saat putaran berjalan bergabung ke
  /// putaran itu dan memicu satu putaran lanjutan.
  ///
  /// Perubahan zona waktu, [force], dan putaran pertama proses yang menurut
  /// [ReminderRefreshGate] sudah jatuh tempo menjadwalkan ulang SEMUA
  /// pengingat (idempoten, ID sama menggantikan):
  /// ini memulihkan alarm yang hilang karena hentikan paksa, pembersih
  /// sistem, atau pencabutan izin alarm tepat waktu.
  Future<void> replan({bool force = false}) {
    final Future<void>? running = _running;
    if (running != null) {
      _again = true;
      _againForce = _againForce || force;
      return running;
    }
    final Future<void> run = _runLoop(force);
    _running = run;
    return run.whenComplete(() => _running = null);
  }

  /// Membatalkan semua pengingat di sistem dan mengosongkan catatan.
  /// Dipakai saat keluar akun (Architecture 6.5, RULE-P072).
  Future<void> cancelAll() async {
    await _platform.initialize();
    await _platform.cancelAll();
    await _store.clear();
  }

  Future<void> _runLoop(bool force) async {
    bool nextForce = force;
    do {
      _again = false;
      await _runOnce(force: nextForce);
      nextForce = _againForce;
      _againForce = false;
    } while (_again);
  }

  Future<void> _runOnce({required bool force}) async {
    await _platform.initialize();
    final ReminderCapabilities caps = await _platform.capabilities();
    final bool timezoneChanged =
        _lastTimezone != null && _lastTimezone != caps.timezoneId;
    _lastTimezone = caps.timezoneId;
    final ReminderRefreshGate? gate = _refreshGate;
    final bool full =
        force ||
        timezoneChanged ||
        (!_refreshedOnce && (gate == null || await gate.isDue()));
    final Stopwatch watch = Stopwatch()..start();
    bool failed = false;

    final ReminderPlanInput input = await _loadInput();
    final DateTime now = _clock();
    final List<PlannedReminder> planned = ReminderPlanner.build(
      tasks: input.tasks,
      reminderOffsets: input.reminderOffsets,
      now: now,
      hideTitle: input.hideTitleOnLockscreen,
      sleep: input.sleep,
      events: input.events,
    );
    final Map<String, StoredReminder> existing = await _store.readAll();
    final Set<String> plannedKeys = <String>{
      for (final PlannedReminder p in planned) p.key,
    };

    // 1. Pengingat yang tidak lagi diperlukan. Alarm yang masih menunggu
    //    dibatalkan; yang sudah berbunyi cukup dihapus dari catatan supaya
    //    notifikasi yang sudah muncul tidak ikut hilang.
    final List<String> deleteKeys = <String>[];
    for (final StoredReminder row in existing.values) {
      if (plannedKeys.contains(row.key)) {
        continue;
      }
      // Alarm berulang tetap hidup walau bunyi tercatatnya sudah lewat.
      if (_isPending(row, now) || ReminderPlanner.isRepeatingKey(row.key)) {
        try {
          await _platform.cancel(row.notifId);
        } on Exception {
          // Dibiarkan di catatan; dicoba lagi pada putaran berikutnya.
          continue;
        }
      }
      deleteKeys.add(row.key);
    }
    if (deleteKeys.isNotEmpty) {
      await _inboxStep(
        (ReminderInbox inbox) => inbox.discardPending(deleteKeys, now: now),
      );
    }

    // 2. Pengingat baru atau berubah.
    final Set<int> usedIds = <int>{
      for (final StoredReminder row in existing.values) row.notifId,
    };
    final List<StoredReminder> upserts = <StoredReminder>[];
    final List<InboxEntryDraft> inboxDrafts = <InboxEntryDraft>[];
    for (final PlannedReminder p in planned) {
      final StoredReminder? row = existing[p.key];
      final int notifId = row?.notifId ?? _newId(p.key, usedIds);
      final String signature = _signature(
        p,
        hide: input.hideTitleOnLockscreen,
        exact: caps.exactAlarmsAllowed,
        timezoneId: caps.timezoneId,
      );
      if (!full && row != null && row.signature == signature) {
        continue;
      }
      // Bunyi berulang yang terjadi selagi aplikasi tertutup.
      inboxDrafts.addAll(_missedRepeats(p, row, now));
      final bool scheduled;
      try {
        scheduled = await _platform.schedule(
          ReminderRequest(
            notifId: notifId,
            fireAt: p.fireAt,
            channel: p.channel,
            title: p.title,
            body: p.body,
            payload: p.payload,
            hideOnLockscreen: input.hideTitleOnLockscreen,
            exact: caps.exactAlarmsAllowed,
            repeat: p.repeat,
          ),
        );
      } on Exception {
        // Tidak dicatat sebagai terjadwal, jadi dicoba lagi nanti.
        failed = true;
        continue;
      }
      if (!scheduled) {
        continue;
      }
      upserts.add(
        StoredReminder(
          key: p.key,
          notifId: notifId,
          fireAt: p.fireAt.toIso8601String(),
          channel: p.channel.id,
          signature: signature,
          taskId: p.taskId,
        ),
      );
      inboxDrafts.add(
        InboxEntryDraft(
          reminderKey: p.key,
          fireAt: p.fireAt,
          channel: p.channel,
          title: p.title,
          body: p.body,
          payload: p.payload,
        ),
      );
    }

    // Kotak Notifikasi lebih dulu daripada catatan jadwal: bila penulisan
    // catatan gagal, putaran berikutnya mencatat ulang (ID sama, idempoten).
    if (inboxDrafts.isNotEmpty) {
      await _inboxStep(
        (ReminderInbox inbox) => inbox.record(inboxDrafts, now: now),
      );
    }
    if (upserts.isNotEmpty || deleteKeys.isNotEmpty) {
      await _store.apply(upserts: upserts, deleteKeys: deleteKeys);
    }
    await _inboxStep((ReminderInbox inbox) => inbox.purge(now: now));
    await _inboxStep(
      (ReminderInbox inbox) => _syncSnoozes(
        inbox,
        now: now,
        openTaskIds: <String>{for (final ReminderTask t in input.tasks) t.id},
        openEventIds: <String>{
          for (final ReminderEvent e in input.events) e.id,
        },
        full: full,
        hide: input.hideTitleOnLockscreen,
        exact: caps.exactAlarmsAllowed,
      ),
    );
    _refreshedOnce = true;
    if (full && !failed) {
      await gate?.markRefreshed();
    }
    // Hanya jumlah dan durasi (RULE-P040).
    if (kDebugMode) {
      debugPrint(
        'reminder replan: full=$full scheduled=${upserts.length} '
        'ms=${watch.elapsedMilliseconds}',
      );
    }
  }

  /// Penundaan dari Kotak Notifikasi: yang tugasnya sudah selesai, dihapus,
  /// atau tak lagi bertenggat dibatalkan; pada putaran penuh sisanya
  /// dijadwalkan ulang (alarm bisa hilang karena hentikan paksa).
  Future<void> _syncSnoozes(
    ReminderInbox inbox, {
    required DateTime now,
    required Set<String> openTaskIds,
    required Set<String> openEventIds,
    required bool full,
    required bool hide,
    required bool exact,
  }) async {
    final List<PendingSnooze> snoozes = await inbox.pendingSnoozes(now: now);
    final List<String> stale = <String>[];
    for (final PendingSnooze snooze in snoozes) {
      final String? taskId = snooze.taskId;
      final String? eventId = ReminderPayload.eventIdOf(snooze.payload);
      if ((taskId != null && !openTaskIds.contains(taskId)) ||
          (eventId != null && !openEventIds.contains(eventId))) {
        try {
          await _platform.cancel(snooze.notifId);
        } on Exception {
          continue;
        }
        stale.add(snooze.id);
      } else if (full) {
        try {
          await _platform.schedule(snooze.toRequest(hide: hide, exact: exact));
        } on Exception {
          // Dicoba lagi pada putaran penuh berikutnya.
        }
      }
    }
    if (stale.isNotEmpty) {
      await inbox.clearSnoozes(stale);
    }
  }

  /// Menjalankan langkah Kotak Notifikasi; galatnya tidak boleh menghentikan
  /// penjadwalan pengingat (tanpa log yang memuat data pengguna, RULE-P040).
  Future<void> _inboxStep(
    Future<void> Function(ReminderInbox inbox) step,
  ) async {
    final ReminderInbox? inbox = _inbox;
    if (inbox == null) {
      return;
    }
    try {
      await step(inbox);
    } on Exception {
      // Dicatat ulang pada putaran berikutnya.
    }
  }

  /// Kemunculan alarm berulang di antara bunyi tercatat [row] dan bunyi
  /// berikutnya, untuk Kotak Notifikasi (ADR-P21). Kosong bila jam atau hari
  /// seri sudah berubah.
  List<InboxEntryDraft> _missedRepeats(
    PlannedReminder p,
    StoredReminder? row,
    DateTime now,
  ) {
    final RepeatFreq? freq = p.repeat;
    final DateTime? last = row == null ? null : DateTime.tryParse(row.fireAt);
    if (freq == null || last == null) {
      return const <InboxEntryDraft>[];
    }
    final DateTime oldest = now.subtract(_missedRetention);
    final List<InboxEntryDraft> missed = <InboxEntryDraft>[];
    DateTime at = ReminderPlanner.shiftPeriod(last, freq, 1);
    while (at.isBefore(p.fireAt)) {
      if (!at.isAfter(now) && at.isAfter(oldest)) {
        missed.add(
          InboxEntryDraft(
            reminderKey: p.key,
            fireAt: at,
            channel: p.channel,
            title: p.title,
            body: p.body,
            payload: p.payload,
          ),
        );
      }
      at = ReminderPlanner.shiftPeriod(at, freq, 1);
    }
    return at == p.fireAt ? missed : const <InboxEntryDraft>[];
  }

  bool _isPending(StoredReminder row, DateTime now) {
    final DateTime? fireAt = DateTime.tryParse(row.fireAt);
    return fireAt != null && fireAt.isAfter(now);
  }

  int _newId(String key, Set<int> usedIds) {
    int id = ReminderHash.notificationId(key);
    while (usedIds.contains(id)) {
      id = ReminderHash.nextNotificationId(id);
    }
    usedIds.add(id);
    return id;
  }

  String _signature(
    PlannedReminder p, {
    required bool hide,
    required bool exact,
    required String timezoneId,
  }) {
    return ReminderHash.fingerprint(
      '${p.fireAt.toIso8601String()}|${p.channel.id}|${p.title}|${p.body}|'
      '${hide ? 1 : 0}|${exact ? 1 : 0}|$timezoneId'
      '${p.repeat == null ? '' : '|${p.repeat!.name}'}',
    );
  }
}
