import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/state/focus_wakelock.dart';

/// Layar menyala selama ada sesi fokus atau istirahat yang berjalan, dan
/// dilepas begitu sesi berhenti atau layar Fokus ditutup (FR-P053).
class FocusWakelockGuard extends ConsumerStatefulWidget {
  const FocusWakelockGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FocusWakelockGuard> createState() => _FocusWakelockGuardState();
}

class _FocusWakelockGuardState extends ConsumerState<FocusWakelockGuard> {
  late final FocusWakelock _wakelock;
  bool _on = false;

  @override
  void initState() {
    super.initState();
    _wakelock = ref.read(focusWakelockProvider);
    ref.listenManual<FocusState>(
      focusControllerProvider,
      (FocusState? _, FocusState next) => _apply(next is FocusRunning),
      fireImmediately: true,
    );
  }

  void _apply(bool on) {
    if (on == _on) {
      return;
    }
    _on = on;
    unawaited(_wakelock.set(enabled: on));
  }

  @override
  void dispose() {
    if (_on) {
      unawaited(_wakelock.set(enabled: false));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
