import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/inbox_repository.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';

final Provider<InboxRepository> inboxRepositoryProvider =
    Provider<InboxRepository>(
      (ref) => InboxRepository(ref.watch(appDatabaseProvider)),
    );

/// Semua baris Kotak Notifikasi, termasuk pengingat yang belum waktunya.
final StreamProvider<List<InboxItem>> inboxRowsProvider =
    StreamProvider<List<InboxItem>>(
      (ref) => ref.watch(inboxRepositoryProvider).watchAll(),
    );

/// Notifikasi yang sudah waktunya pada jam sekarang, terbaru lebih dulu
/// (FR-P027). Dihitung ulang tiap [AppConstants.inboxRefreshInterval] agar
/// pengingat yang baru jatuh tempo muncul tanpa perubahan data.
final Provider<AsyncValue<List<InboxItem>>> inboxItemsProvider =
    Provider<AsyncValue<List<InboxItem>>>((ref) {
      final DateTime now = ref.watch(clockProvider)();
      final Timer timer = Timer(
        AppConstants.inboxRefreshInterval,
        ref.invalidateSelf,
      );
      ref.onDispose(timer.cancel);
      return ref
          .watch(inboxRowsProvider)
          .whenData((List<InboxItem> rows) => InboxItem.visible(rows, now));
    });

/// Jumlah notifikasi belum dibaca untuk lencana lonceng di Beranda.
final Provider<int> inboxUnreadCountProvider = Provider<int>((ref) {
  final List<InboxItem>? items = ref.watch(inboxItemsProvider).value;
  if (items == null) {
    return 0;
  }
  return InboxItem.unreadCount(items, ref.watch(clockProvider)());
});

/// Notifikasi aplikasi menyala di sistem (mockup 46). `true` bila gagal
/// dibaca, supaya riwayat tetap tampil. Dibaca ulang saat aplikasi kembali
/// dari pengaturan HP.
final FutureProvider<bool> notificationsEnabledProvider =
    FutureProvider.autoDispose<bool>((ref) async {
      try {
        final status = await ref.watch(reminderPermissionsProvider).read();
        return status.notificationsEnabled;
      } on Object {
        return true;
      }
    });
