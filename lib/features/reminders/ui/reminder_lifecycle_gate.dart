import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/reminders/state/reminder_navigation.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_controller.dart';
import 'package:relaxplan/features/reminders/state/reminder_triggers.dart';

/// Membungkus aplikasi: memasang pemicu pengingat dan pengarah ketukan
/// notifikasi, dan menghitung ulang jadwal saat aplikasi kembali ke depan
/// (Architecture 6.3 langkah 3). Tanpa proses latar belakang.
class ReminderLifecycleGate extends ConsumerStatefulWidget {
  const ReminderLifecycleGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderLifecycleGate> createState() =>
      _ReminderLifecycleGateState();
}

class _ReminderLifecycleGateState extends ConsumerState<ReminderLifecycleGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(reminderTriggersProvider);
    ref.read(reminderNavigationProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(reminderTriggersProvider).request();
      // Izin dapat berubah di pengaturan sistem (kartu di Beranda).
      unawaited(ref.read(reminderSetupControllerProvider.notifier).refresh());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
