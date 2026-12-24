import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Meminta penjadwalan ulang pengingat dengan penundaan, supaya perubahan
/// beruntun digabung (Architecture 6.3).
class ReminderTriggers {
  ReminderTriggers(this._scheduler, {required this._debounce});

  final ReminderScheduler _scheduler;
  final Duration _debounce;
  Timer? _timer;

  void request() {
    _timer?.cancel();
    _timer = Timer(_debounce, () => unawaited(_run()));
  }

  Future<void> _run() async {
    try {
      await _scheduler.replan();
    } on Exception {
      // Gagal sementara; dicoba lagi pada pemicu berikutnya (tanpa log
      // yang memuat data pengguna, RULE-P040).
    }
  }

  void dispose() => _timer?.cancel();
}

/// Pemicu `replan()`: perubahan tugas atau pengaturan di basis data (mutasi
/// lokal dan hasil pull), serta saat dibuat (aplikasi dibuka). Kembali ke
/// depan dipicu oleh `ReminderLifecycleGate`.
final Provider<ReminderTriggers> reminderTriggersProvider =
    Provider<ReminderTriggers>((ref) {
      final ReminderTriggers triggers = ReminderTriggers(
        ref.watch(reminderSchedulerProvider),
        debounce: AppConstants.reminderReplanDebounce,
      );
      ref.listen(tasksProvider, (previous, next) => triggers.request());
      ref.listen(
        eventRemindersProvider,
        (previous, next) => triggers.request(),
      );
      ref.listen(settingsProvider, (previous, next) => triggers.request());
      ref.onDispose(triggers.dispose);
      triggers.request();
      return triggers;
    });
