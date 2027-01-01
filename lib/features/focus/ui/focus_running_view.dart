import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/ui/focus_task_detail_sheet.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/features/planner/state/plan_title_provider.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/breathing.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';

/// Fokus: timer berjalan (SCR-P28, mockup 23). Sisa waktu dihitung dari cap
/// waktu mulai dan jam sistem (RULE-P075). Cincin berisi "Fokus", judul tugas
/// dan rencananya di bawahnya, serta tombol "Detail tugas" (mockup 24) bila
/// sesi terikat tugas. Tanpa bar; keluar lewat tombol X atau kembali (dialog, mockup 25);
/// sesi yang waktunya habis dicatat otomatis begitu layar melihatnya.
class FocusRunningView extends ConsumerStatefulWidget {
  const FocusRunningView({super.key, required this.session});

  final ActiveFocus session;

  @override
  ConsumerState<FocusRunningView> createState() => _FocusRunningViewState();
}

class _FocusRunningViewState extends ConsumerState<FocusRunningView> {
  /// Panel Detail tugas terbuka: cincin mengecil ke atas (mockup 24).
  bool _detailOpen = false;

  Future<void> _openDetail(String taskId) async {
    setState(() => _detailOpen = true);
    await FocusTaskDetailSheet.show(context, taskId: taskId);
    if (mounted) {
      setState(() => _detailOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ActiveFocus session = widget.session;
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final FocusController controller = ref.read(
      focusControllerProvider.notifier,
    );
    final String? id = session.taskId;
    final Task? task = id == null
        ? null
        : ref.watch(taskByIdProvider(id)).value;
    final String? planId = task?.planId;
    final String? plan = planId == null
        ? null
        : ref.watch(planTitleProvider(planId)).value;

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
            // Sama dengan tombol kembali: dialog keluar (lihat FocusScreen).
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                key: const Key('focus_exit_button'),
                tooltip: AppTexts.close,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(RbIcons.close, color: colors.primary),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      CountdownBuilder(
                        until: session.endsAt,
                        now: ref.watch(clockProvider),
                        builder: (BuildContext context, Duration remaining) {
                          if (remaining == Duration.zero) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (context.mounted) {
                                unawaited(controller.completeIfDue());
                              }
                            });
                          }
                          // Cincin bernapas pelan = loop tak hingga ke-2.
                          return Breathing(
                            child: FocusTimerDial(
                              plate: true,
                              remaining: remaining,
                              plannedSeconds: session.plannedSeconds,
                              caption: AppTexts.focusRingCaption,
                              track: colors.soft,
                              compact: _detailOpen,
                            ),
                          );
                        },
                      ),
                      if (task != null && !_detailOpen) ...<Widget>[
                        SizedBox(height: space.sectionGap),
                        Text(
                          task.title,
                          key: const Key('focus_running_task_title'),
                          style: text.h3,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (plan != null)
                          Text(
                            plan,
                            style: text.small.copyWith(
                              color: colors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (task != null && !_detailOpen) ...<Widget>[
              SizedBox(height: space.md),
              Center(
                child: TextButton.icon(
                  key: const Key('focus_detail_button'),
                  onPressed: () => unawaited(_openDetail(task.id)),
                  icon: const Icon(RbIcons.collapse, size: RbSize.iconSmall),
                  label: const Text(AppTexts.focusDetailTask),
                  style: TextButton.styleFrom(
                    backgroundColor: colors.card,
                    foregroundColor: colors.primary,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(0, RbSize.touchTarget),
                    padding: EdgeInsets.symmetric(horizontal: space.lg),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
