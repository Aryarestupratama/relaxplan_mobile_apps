import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/reminders/state/lock_screen.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet_flow.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet_labels.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Pengingat layar penuh di atas layar kunci (mockup 29). "Selesai" dan
/// "Tunda" berjalan tanpa membuka kunci; "Mulai fokus" dan "Buka tugas"
/// meminta pengguna membuka kunci dulu. Judul mengikuti pengaturan
/// "sembunyikan judul di layar kunci" (RULE-P045).
class ReminderScreen extends ConsumerStatefulWidget {
  const ReminderScreen({required this.taskId, super.key});

  final String taskId;

  @override
  ConsumerState<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends ConsumerState<ReminderScreen> {
  bool _busy = false;

  /// Lepas dari layar kunci dulu, baru pindah ke Beranda.
  Future<void> _close() async {
    await ref.read(lockScreenProvider).release();
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  Future<void> _openUnlocked(String location) async {
    final LockScreen lock = ref.read(lockScreenProvider);
    if (!await lock.unlock()) {
      return;
    }
    await lock.release();
    if (!mounted) {
      return;
    }
    final GoRouter router = GoRouter.of(context);
    router.go(AppRoutes.home);
    unawaited(router.push<void>(location));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final AsyncValue<Task?> loaded = ref.watch(taskByIdProvider(widget.taskId));
    final Task? task = loaded.value;
    final Category? category = task == null
        ? null
        : ref.watch(categoryMapProvider)[task.categoryId];
    // Hanya "Hari ini 16.00", tanpa sisa waktu.
    final String when = task == null
        ? ''
        : ReminderSheetLabels.when(
            task: task,
            clock: ref.watch(dayClockProvider),
            now: ref.watch(clockProvider)(),
          ).split(' · ').first;
    final bool open = task?.status != TaskStatus.done;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          unawaited(_close());
        }
      },
      child: Scaffold(
        backgroundColor: colors.tint,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(space.screenPadding),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 2 * space.screenPadding,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          SizedBox(height: constraints.maxHeight * 0.04),
                          Container(
                            padding: EdgeInsets.all(space.xl),
                            decoration: BoxDecoration(
                              color: colors.card,
                              borderRadius: RbRadius.bubble,
                              boxShadow: RbShadow.card(colors),
                            ),
                            child: Column(
                              children: <Widget>[
                                Container(
                                  width: RbSize.stoppedIconCircle,
                                  height: RbSize.stoppedIconCircle,
                                  decoration: BoxDecoration(
                                    color: colors.soft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    RbIcons.bell,
                                    color: colors.primary,
                                  ),
                                ),
                                SizedBox(height: space.lg),
                                Text(
                                  AppTexts.remindersTitle,
                                  style: text.small,
                                ),
                                SizedBox(height: space.xs),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    task?.title ?? '',
                                    style: text.h2,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                if (when.isNotEmpty) ...<Widget>[
                                  SizedBox(height: space.sm),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Icon(
                                        RbIcons.clock,
                                        size: RbSize.iconStatus,
                                        color: colors.warning,
                                      ),
                                      SizedBox(width: space.xs),
                                      Flexible(
                                        child: Text(
                                          when,
                                          style: text.small.copyWith(
                                            color: colors.warning,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (category != null) ...<Widget>[
                                  SizedBox(height: space.xs),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Container(
                                        width: RbSize.categoryDot,
                                        height: RbSize.categoryDot,
                                        decoration: BoxDecoration(
                                          color: colors.categoryDot(
                                            category.colorKey,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: space.xs),
                                      Flexible(
                                        child: Text(
                                          category.name,
                                          style: text.small,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          SizedBox(height: space.sectionGap),
                          if (task != null && open) ...<Widget>[
                            TapShrink(
                              child: FilledButton(
                                key: const Key('reminder_screen_focus'),
                                onPressed: () => _run(
                                  () => _openUnlocked(
                                    AppRoutes.focusPath(taskId: task.id),
                                  ),
                                ),
                                child: const Text(AppTexts.focusOpen),
                              ),
                            ),
                            SizedBox(height: space.xs),
                            TapShrink(
                              child: OutlinedButton(
                                key: const Key('reminder_screen_done'),
                                onPressed: () => _run(() async {
                                  await ReminderSheetFlow.complete(
                                    context,
                                    ref,
                                    task,
                                  );
                                  await _close();
                                }),
                                child: const Text(AppTexts.statusDone),
                              ),
                            ),
                            SizedBox(height: space.xs),
                          ],
                          Row(
                            children: <Widget>[
                              if (task != null && open)
                                Expanded(
                                  child: TextButton(
                                    key: const Key('reminder_screen_snooze'),
                                    onPressed: () => _run(() async {
                                      await ReminderSheetFlow.snooze(
                                        context,
                                        ref,
                                        task.id,
                                      );
                                      await _close();
                                    }),
                                    child: const Text(
                                      AppTexts.reminderSnoozeTenMinutes,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              Expanded(
                                child: TextButton(
                                  key: const Key('reminder_screen_open'),
                                  onPressed: () => _run(
                                    () => _openUnlocked(
                                      AppRoutes.taskDetailPath(widget.taskId),
                                    ),
                                  ),
                                  child: const Text(
                                    AppTexts.focusOpenTask,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
