import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_state.dart';

/// Membungkus aplikasi: memasang pemicu sinkron otomatis dan menjalankan
/// sinkron saat aplikasi kembali ke depan (Architecture 6.1 langkah 2).
/// Tidak memakai proses latar belakang.
class SyncLifecycleGate extends ConsumerStatefulWidget {
  const SyncLifecycleGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SyncLifecycleGate> createState() => _SyncLifecycleGateState();
}

class _SyncLifecycleGateState extends ConsumerState<SyncLifecycleGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(syncTriggersProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref.read(syncControllerProvider.notifier).request(SyncTrigger.resume),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
