import 'package:drift/drift.dart';
import 'package:relaxplan/core/sync/sync_state_store.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/tables/attachment_links.dart';
import 'package:relaxplan/core/db/tables/attachments.dart';
import 'package:relaxplan/core/db/tables/categories.dart';
import 'package:relaxplan/core/db/tables/event_reminders.dart';
import 'package:relaxplan/core/db/tables/focus_sessions.dart';
import 'package:relaxplan/core/db/tables/inbox_notifications.dart';
import 'package:relaxplan/core/db/tables/notes.dart';
import 'package:relaxplan/core/db/tables/outbox_entries.dart';
import 'package:relaxplan/core/db/tables/plans.dart';
import 'package:relaxplan/core/db/tables/scheduled_reminders.dart';
import 'package:relaxplan/core/db/tables/sleep_conflicts.dart';
import 'package:relaxplan/core/db/tables/sleep_logs.dart';
import 'package:relaxplan/core/db/tables/subtasks.dart';
import 'package:relaxplan/core/db/tables/sync_state_entries.dart';
import 'package:relaxplan/core/db/tables/tasks.dart';
import 'package:relaxplan/core/db/tables/user_settings.dart';

part 'app_database.g.dart';

/// Basis data lokal (ADR-P01). UI membaca dari sini; tulis hanya lewat
/// repository dalam satu transaksi bersama antrean (RULE-P034).
@DriftDatabase(
  tables: <Type>[
    Categories,
    Plans,
    Tasks,
    Subtasks,
    UserSettings,
    OutboxEntries,
    SyncStateEntries,
    ScheduledReminders,
    FocusSessions,
    InboxNotifications,
    Notes,
    Attachments,
    AttachmentLinks,
    SleepLogs,
    SleepConflicts,
    EventReminders,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Naikkan setiap perubahan skema dan tambah langkah di [migration]
  /// (RULE-P037). Berkas `app_database.g.dart` di-commit (TASK-P005).
  @override
  int get schemaVersion => 14;

  /// Menghapus seluruh data lokal akun lalu membuat ulang baris pengaturan
  /// bawaan, dalam satu transaksi. Hanya untuk keluar akun dan sesi yang
  /// berakhir (RULE-P037, Architecture 6.5). Semua tabel ikut terhapus,
  /// termasuk tabel yang ditambah kemudian.
  Future<void> clearAllData() {
    return transaction(() async {
      for (final table in allTables.toList().reversed) {
        await delete(table).go();
      }
      await into(userSettings).insert(
        UserSettingsCompanion(id: const Value(AppConstants.settingsLocalId)),
      );
    });
  }

  /// Migrasi 1 ke 2 (TASK-P031, OQ-P12): ID baris pengaturan lokal dan
  /// `entity_id` mutasi `settings` di antrean berganti dari `settings`
  /// menjadi `me`, sama dengan ID entitas di protokol sinkron. Data lain
  /// tidak disentuh. Dibuat publik agar dapat diuji (RULE-P037).
  Future<void> renameSettingsIdToMe() async {
    await customStatement(
      'UPDATE OR IGNORE user_settings SET id = ? WHERE id = ?',
      <Object?>[
        AppConstants.settingsLocalId,
        AppConstants.legacySettingsLocalId,
      ],
    );
    await customStatement('DELETE FROM user_settings WHERE id = ?', <Object?>[
      AppConstants.legacySettingsLocalId,
    ]);
    await customStatement(
      "UPDATE outbox SET entity_id = ? WHERE entity = 'settings' "
      'AND entity_id = ?',
      <Object?>[
        AppConstants.settingsLocalId,
        AppConstants.legacySettingsLocalId,
      ],
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
      await into(userSettings).insert(
        UserSettingsCompanion(id: const Value(AppConstants.settingsLocalId)),
      );
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await renameSettingsIdToMe();
      }
      if (from < 3) {
        // TASK-P040: tabel pengingat terjadwal (ENT-L03). Data lain tidak
        // disentuh (RULE-P037).
        await migrator.createTable(scheduledReminders);
      }
      if (from < 4) {
        // TASK-P071 (Fase 2): jam blok tugas, pengaturan Pomodoro, dan tabel
        // sesi fokus (ENT-P07). Baris yang ada mendapat nilai bawaan yang sama
        // dengan server; data lain tidak disentuh (RULE-P037).
        await migrator.addColumn(tasks, tasks.startTime);
        await migrator.addColumn(tasks, tasks.endTime);
        await migrator.addColumn(
          userSettings,
          userSettings.pomodoroFocusMinutes,
        );
        await migrator.addColumn(
          userSettings,
          userSettings.pomodoroShortBreakMinutes,
        );
        await migrator.addColumn(
          userSettings,
          userSettings.pomodoroLongBreakMinutes,
        );
        await migrator.addColumn(userSettings, userSettings.pomodoroCycles);
        await migrator.createTable(focusSessions);
      }
      if (from < 5) {
        // TASK-P079 (Fase 2): riwayat pengingat untuk Kotak Notifikasi
        // (ENT-L04). Hanya menambah tabel; data lain tidak disentuh
        // (RULE-P037).
        await migrator.createTable(inboxNotifications);
      }
      if (from < 6) {
        // TASK-P091 (Fase 3): catatan. Kursor dibuang karena versi lama
        // melewati entitas `note`; pull berikutnya menarik semuanya lagi.
        // Antrean dan baris lokal tidak disentuh (RULE-P037).
        await migrator.createTable(notes);
        await migrator.createIndex(idxNotesNoteDate);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 7) {
        // Pengingat per tugas: kolom baru kosong berarti mengikuti
        // pengaturan global. Kursor dibuang agar pull berikutnya membawa
        // kolom ini untuk tugas yang sudah ada; data lain tidak disentuh
        // (RULE-P037).
        await migrator.addColumn(tasks, tasks.reminderOffsets);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 8) {
        // TASK-P100 (Fase 3): lampiran berkas dan tautan. Kursor dibuang
        // karena versi lama melewati entitas `attachment` dan `link`; pull
        // berikutnya menarik semuanya lagi. Antrean dan baris lokal tidak
        // disentuh (RULE-P037).
        await migrator.createTable(attachments);
        await migrator.createIndex(idxAttachmentsOwner);
        await migrator.createTable(attachmentLinks);
        await migrator.createIndex(idxAttachmentLinksOwner);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 9) {
        // TASK-P122 (Fase 3): catatan tidur manual (ENT-P12). Kursor dibuang
        // karena versi lama melewati entitas `sleep_log`; pull berikutnya
        // menarik semuanya lagi. Antrean dan baris lokal tidak disentuh
        // (RULE-P037).
        await migrator.createTable(sleepLogs);
        await migrator.createIndex(idxSleepLogsSleepDate);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 10) {
        // TASK-P125: riwayat bentrok jam tidur, hanya lokal. Hanya menambah
        // tabel; kursor sinkron dan data lain tidak disentuh (RULE-P037).
        await migrator.createTable(sleepConflicts);
        await migrator.createIndex(idxSleepConflictsDate);
      }
      if (from < 11) {
        // TASK-P131 (Fase 4): penilaian Penting dan Mendesak pada tugas;
        // kosong = belum dinilai. Kursor dibuang agar pull berikutnya
        // membawa kolom ini untuk tugas yang sudah ada; antrean dan baris
        // lokal tidak disentuh (RULE-P037).
        await migrator.addColumn(tasks, tasks.isImportant);
        await migrator.addColumn(tasks, tasks.isUrgent);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 12) {
        // TASK-P139 (FR-P036): tema warna pada pengaturan. Baris yang ada
        // mendapat `lavender`, sama dengan bawaan server. Kursor dibuang agar
        // pull berikutnya membawa tema yang tersimpan di server; antrean dan
        // baris lokal tidak disentuh (RULE-P037).
        await migrator.addColumn(userSettings, userSettings.theme);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 13) {
        // TASK-P159 (FR-P055): pengingat acara (ENT-P13). Kursor dibuang
        // karena versi lama melewati entitas `event_reminder`; antrean dan
        // baris lokal tidak disentuh (RULE-P037).
        await migrator.createTable(eventReminders);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
      if (from < 14) {
        // TASK-P161b (FR-P056): aturan pengulangan tugas. Kursor dibuang
        // agar pull berikutnya membawa kolom ini (RULE-P037).
        await migrator.addColumn(tasks, tasks.repeatRule);
        await (delete(
          syncStateEntries,
        )..where((s) => s.key.equals(SyncStateStore.cursorKey))).go();
      }
    },
  );
}
