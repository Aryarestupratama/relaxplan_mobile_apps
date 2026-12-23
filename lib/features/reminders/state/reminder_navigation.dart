import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/router/router_provider.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/reminders/state/lock_screen.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';

/// ID tugas dari notifikasi yang diketuk dan menunggu aplikasi siap
/// membukanya (sesi masih dibaca, dst.).
class PendingReminderTarget extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String taskId) => state = taskId;

  void clear() => state = null;
}

final NotifierProvider<PendingReminderTarget, String?>
pendingReminderTargetProvider =
    NotifierProvider<PendingReminderTarget, String?>(PendingReminderTarget.new);

/// Notifikasi akhir sesi fokus diketuk dan menunggu aplikasi siap membuka
/// layar Fokus (TASK-P075).
class PendingFocusTarget extends Notifier<bool> {
  @override
  bool build() => false;

  void set() => state = true;

  void clear() => state = false;
}

final NotifierProvider<PendingFocusTarget, bool> pendingFocusTargetProvider =
    NotifierProvider<PendingFocusTarget, bool>(PendingFocusTarget.new);

/// Membuka layar Fokus dari notifikasi. Di-override pada pengujian. Beranda
/// lebih dulu agar tombol kembali berakhir di sana.
final Provider<void Function()> reminderFocusOpenerProvider =
    Provider<void Function()>((ref) {
      return () {
        final GoRouter router = ref.read(routerProvider);
        router.go(AppRoutes.home);
        unawaited(router.push<void>(AppRoutes.focus));
      };
    });

/// ID tugas yang sheet Pengingat-nya menunggu ditampilkan Beranda (mockup
/// 28). Beranda membacanya lalu mengosongkannya.
class ReminderSheetTarget extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String taskId) => state = taskId;

  void clear() => state = null;
}

final NotifierProvider<ReminderSheetTarget, String?>
reminderSheetTargetProvider = NotifierProvider<ReminderSheetTarget, String?>(
  ReminderSheetTarget.new,
);

/// Tombol notifikasi (mockup 30) yang menunggu dijalankan Beranda; null
/// berarti notifikasinya diketuk biasa.
class ReminderActionTarget extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? action) => state = action;
}

final NotifierProvider<ReminderActionTarget, String?>
reminderActionTargetProvider = NotifierProvider<ReminderActionTarget, String?>(
  ReminderActionTarget.new,
);

/// Membuka tugas dari notifikasi (mockup 28): Beranda dengan sheet Pengingat
/// (Mulai fokus, Selesai, Tunda, Buka tugas). Detail tugas dibuka dari
/// "Buka tugas". Di-override pada pengujian.
///
/// Beranda lebih dulu agar tombol kembali berakhir di sana, juga saat
/// aplikasi baru dibuka dari notifikasi.
final Provider<void Function(String taskId)> reminderTaskOpenerProvider =
    Provider<void Function(String taskId)>((ref) {
      return (String taskId) {
        unawaited(() async {
          final bool locked = await ref
              .read(lockScreenProvider)
              .takeLockedLaunch();
          final GoRouter router = ref.read(routerProvider);
          // HP terkunci: layar penuh (mockup 29), bukan Beranda, agar daftar
          // tugas tidak tampil di atas layar kunci.
          if (locked && ref.read(reminderActionTargetProvider) == null) {
            router.go(AppRoutes.reminderScreenPath(taskId));
            return;
          }
          router.go(AppRoutes.home);
          ref.read(reminderSheetTargetProvider.notifier).set(taskId);
        }());
      };
    });

/// Ketukan notifikasi acara yang menunggu sesi siap.
class PendingEventTarget extends Notifier<bool> {
  @override
  bool build() => false;

  void set() => state = true;

  void clear() => state = false;
}

final NotifierProvider<PendingEventTarget, bool> pendingEventTargetProvider =
    NotifierProvider<PendingEventTarget, bool>(PendingEventTarget.new);

/// Membuka daftar acara di atas Beranda. Di-override pada pengujian.
final Provider<void Function()> reminderEventOpenerProvider =
    Provider<void Function()>((ref) {
      return () {
        final GoRouter router = ref.read(routerProvider);
        router.go(AppRoutes.home);
        unawaited(router.push(AppRoutes.events));
      };
    });

/// Mengarahkan ketukan notifikasi ke Detail tugas atau layar Fokus
/// (Architecture 6.3 langkah 6). Payload hanya berisi ID (RULE-P045). Dibuka hanya bila sudah masuk
/// dan terverifikasi; bila belum masuk, tujuan dibuang.
final Provider<void> reminderNavigationProvider = Provider<void>((ref) {
  final ReminderPlatform platform = ref.watch(reminderPlatformProvider);

  void openIfReady() {
    final String? taskId = ref.read(pendingReminderTargetProvider);
    final bool focus = ref.read(pendingFocusTargetProvider);
    final bool event = ref.read(pendingEventTargetProvider);
    if (taskId == null && !focus && !event) {
      return;
    }
    final SessionState session = ref.read(sessionControllerProvider);
    if (session is SignedOut) {
      ref.read(pendingReminderTargetProvider.notifier).clear();
      ref.read(pendingFocusTargetProvider.notifier).clear();
      ref.read(pendingEventTargetProvider.notifier).clear();
      return;
    }
    if (session is! SignedIn || !session.isVerified) {
      return;
    }
    if (taskId != null) {
      ref.read(pendingReminderTargetProvider.notifier).clear();
      ref.read(reminderTaskOpenerProvider)(taskId);
    }
    if (focus) {
      ref.read(pendingFocusTargetProvider.notifier).clear();
      ref.read(reminderFocusOpenerProvider)();
    }
    if (event) {
      ref.read(pendingEventTargetProvider.notifier).clear();
      ref.read(reminderEventOpenerProvider)();
    }
  }

  void receive(String? value) {
    final (:action, :payload) = ReminderPayload.split(value);
    if (ReminderPayload.isFocus(payload)) {
      ref.read(pendingFocusTargetProvider.notifier).set();
      openIfReady();
      return;
    }
    if (ReminderPayload.eventIdOf(payload) != null) {
      ref.read(pendingEventTargetProvider.notifier).set();
      openIfReady();
      return;
    }
    final String? taskId = ReminderPayload.taskIdOf(payload);
    if (taskId == null) {
      return;
    }
    ref.read(reminderActionTargetProvider.notifier).set(action);
    ref.read(pendingReminderTargetProvider.notifier).set(taskId);
    openIfReady();
  }

  final StreamSubscription<String> subscription = platform.taps.listen(receive);
  ref.onDispose(() => unawaited(subscription.cancel()));
  ref.listen(sessionControllerProvider, (previous, next) => openIfReady());

  // Aplikasi dibuka dari notifikasi saat prosesnya mati.
  unawaited(() async {
    try {
      await platform.initialize();
      receive(await platform.takeLaunchPayload());
    } on Exception {
      // Tanpa plugin siap, tidak ada tujuan yang dapat dibuka.
    }
  }());
});
