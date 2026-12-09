import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/startup/state/update_gate_controller.dart';
import 'package:relaxplan/features/startup/ui/update_required_screen.dart';

/// Membungkus navigator: memeriksa versi saat aplikasi dibuka dan saat
/// kembali ke depan. Aplikasi tidak menunggu pemeriksaan untuk tampil
/// (offline-first); bila ternyata wajib diperbarui, seluruh isinya (termasuk
/// dialog dan sheet) diganti [UpdateRequiredScreen].
class AppUpdateGate extends ConsumerStatefulWidget {
  const AppUpdateGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends ConsumerState<AppUpdateGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _check();
    }
  }

  void _check() => unawaited(ref.read(updateGateProvider.notifier).check());

  @override
  Widget build(BuildContext context) {
    return ref.watch(updateGateProvider)
        ? const UpdateRequiredScreen()
        : widget.child;
  }
}
