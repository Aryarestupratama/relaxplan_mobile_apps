import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/ui/focus_task_card.dart';
import 'package:relaxplan/features/focus/ui/focus_task_picker.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Fokus: siap mulai (SCR-P27). Menampilkan lama satu sesi menurut
/// pengaturan Pomodoro, tugas opsional, dan tombol mulai. Tidak ada yang
/// dipaksa: layar bisa ditutup kapan saja.
class FocusReadyView extends ConsumerStatefulWidget {
  const FocusReadyView({super.key, this.initialTaskId});

  /// Tugas yang sudah terikat saat layar dibuka (mis. dari Detail tugas).
  final String? initialTaskId;

  @override
  ConsumerState<FocusReadyView> createState() => _FocusReadyViewState();
}

class _FocusReadyViewState extends ConsumerState<FocusReadyView> {
  String? _taskId;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _taskId = widget.initialTaskId;
  }

  Future<void> _pickTask() async {
    final String? picked = await FocusTaskPicker.show(context);
    if (picked != null && mounted) {
      setState(() => _taskId = picked);
    }
  }

  Future<void> _start() async {
    if (_starting) {
      return;
    }
    setState(() => _starting = true);
    final bool started = await ref
        .read(focusControllerProvider.notifier)
        .start(taskId: _taskId);
    if (!mounted) {
      return;
    }
    setState(() => _starting = false);
    if (!started) {
      Snack.show(context, AppTexts.focusStartFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int minutes = ref.watch(focusPlannedMinutesProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.sm,
          space.screenPadding,
          space.screenPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          AppTexts.focusPlanned(minutes),
                          style: text.h2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: space.sm),
                      Text(
                        AppTexts.focusReadyHint,
                        style: text.body.copyWith(color: colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: space.sectionGap),
                      FocusTaskCard(
                        taskId: _taskId,
                        onPick: _pickTask,
                        onClear: () => setState(() => _taskId = null),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            FilledButton(
              key: const Key('focus_start_button'),
              onPressed: _starting ? null : _start,
              child: const Text(AppTexts.focusStart),
            ),
          ],
        ),
      ),
    );
  }
}
