import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/sync/sync_report.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/home/state/home_providers.dart';
import 'package:relaxplan/features/home/state/home_week_summary.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/features/home/ui/ai_offline_card.dart';
import 'package:relaxplan/features/home/ui/home_avatar.dart';
import 'package:relaxplan/features/home/ui/home_empty_view.dart';
import 'package:relaxplan/features/home/ui/home_labels.dart';
import 'package:relaxplan/features/home/ui/home_search_field.dart';
import 'package:relaxplan/features/home/ui/home_task_card.dart';
import 'package:relaxplan/features/home/ui/progress_card.dart';
import 'package:relaxplan/features/home/ui/reminder_hint_card.dart';
import 'package:relaxplan/features/home/ui/week_summary_grid.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/reminders/state/reminder_navigation.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_controller.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet_flow.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_display.dart';
import 'package:relaxplan/features/sync/ui/offline_banner.dart';
import 'package:relaxplan/features/sync/ui/sync_status_chip.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Beranda (SCR-P09, FR-P007; mockup 8): sapaan, kolom cari, kartu "Hari
/// ini", ringkasan minggu, dan daftar tugas hari ini. Semua data dibaca dari basis data lokal, jadi layar
/// bekerja penuh tanpa internet. "Hari" mengikuti jam awal hari (FR-P009).
/// Status sinkron tampil halus lewat `SyncStatusChip` (kecuali "Tersimpan"); bila putaran
/// sinkron terakhir tidak menjangkau server, `OfflineBanner` muncul sampai
/// ditutup (Design bagian 4, TASK-P035). Tombol Tambah tugas dan pintu ke
/// Fokus ada di navigasi bawah (TASK-P072).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Aplikasi dibuka dari notifikasi: tujuannya sudah menunggu saat Beranda
    // pertama tampil (mockup 28).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_openReminderSheet(ref.read(reminderSheetTargetProvider)));
      }
    });
  }

  /// Sheet Pengingat untuk tugas dari notifikasi yang diketuk. Tugas yang
  /// sudah tidak ada membuka Detail tugas, yang menampilkan keadaan itu.
  Future<void> _openReminderSheet(String? taskId) async {
    if (taskId == null) {
      return;
    }
    ref.read(reminderSheetTargetProvider.notifier).clear();
    final String? action = ref.read(reminderActionTargetProvider);
    ref.read(reminderActionTargetProvider.notifier).set(null);
    final Task? task = await ref.read(taskByIdProvider(taskId).future);
    if (!mounted) {
      return;
    }
    if (task == null) {
      unawaited(context.push<void>(AppRoutes.taskDetailPath(taskId)));
      return;
    }
    // Tombol notifikasi (mockup 30) langsung dijalankan, tanpa sheet.
    switch (action) {
      case ReminderPayload.actionDone:
        await ReminderSheetFlow.complete(context, ref, task);
      case ReminderPayload.actionSnooze:
        await ReminderSheetFlow.snooze(context, ref, task.id);
      default:
        await ReminderSheetFlow.run(context, ref, task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<TodayModel> today = ref.watch(todayModelProvider);
    final space = context.rbSpace;

    ref.listen<String?>(
      reminderSheetTargetProvider,
      (String? previous, String? next) => unawaited(_openReminderSheet(next)),
    );

    // Mutasi yang ditolak server sudah dipulihkan: beri tahu sekali.
    ref.listen<int>(
      syncControllerProvider.select((state) => state.recoveredCount),
      (int? previous, int next) {
        if (next > 0) {
          Snack.show(context, AppTexts.syncRecovered);
          ref.read(syncControllerProvider.notifier).acknowledgeRecovered();
        }
      },
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: today.when(
          // Data lokal tampil seketika; tidak ada spinner penuh layar
          // (Design bagian 4).
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stackTrace) => Padding(
            padding: EdgeInsets.all(space.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.errorGeneric,
              onRetry: () => ref.invalidate(tasksProvider),
            ),
          ),
          data: _buildContent,
        ),
      ),
    );
  }

  Widget _buildContent(TodayModel model) {
    final space = context.rbSpace;
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, Category> categoryMap = ref.watch(categoryMapProvider);
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );
    final SyncDisplay syncDisplay = ref.watch(syncDisplayProvider);

    Widget card(Task task) {
      final String? categoryId = task.categoryId;
      return HomeTaskCard(
        task: task,
        category: categoryId == null ? null : categoryMap[categoryId],
        clock: clock,
        now: now,
        onToggleDone: () => toggleTaskDone(context, ref, task),
        subtaskProgress: progress[task.id],
        onOpen: () => context.push(AppRoutes.taskDetailPath(task.id)),
        onReschedule: () => openTaskForm(context, task: task),
      );
    }

    final bool blank = model.listIsEmpty;
    // Daftar hanya memuat yang belum selesai; yang selesai ada di "Lihat
    // semua" (mockup 8).
    final List<Task> shown = model.forStatuses(const <int>{
      TaskStatus.todo,
      TaskStatus.doing,
    });
    final bool offline = syncDisplay == SyncDisplay.offline;
    final bool banner = ref.watch(offlineBannerVisibleProvider);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        // Tetap bisa ditarik walau isinya pendek.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.lg,
          space.screenPadding,
          space.xl,
        ),
        children: <Widget>[
          Staggered(
            duration: RbMotion.appearLong,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(
                displayDate: clock.displayDate(now),
                name: ref.watch(userDisplayNameProvider),
                onOpenSettings: () => context.push(AppRoutes.settings),
              ),
              SizedBox(height: space.sectionGap),
              if (banner) ...<Widget>[
                OfflineBanner(
                  onDismiss: () => ref
                      .read(offlineBannerDismissedProvider.notifier)
                      .dismiss(),
                ),
                SizedBox(height: space.md),
              ],
              // "Tersimpan" disembunyikan; "Offline" tidak diulang selama banner
              // masih tampil.
              if (syncDisplay != SyncDisplay.saved &&
                  !(banner && offline)) ...<Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SyncStatusChip(display: syncDisplay),
                ),
                SizedBox(height: space.md),
              ],
              if (ref.watch(reminderHintVisibleProvider)) ...<Widget>[
                ReminderHintCard(
                  onAction: () => context.push(AppRoutes.reminders),
                  onClose: () => ref
                      .read(reminderHintDismissedProvider.notifier)
                      .dismiss(),
                ),
                SizedBox(height: space.sectionGap),
              ],
              if (blank)
                HomeEmptyView(
                  onAddTask: () => openTaskForm(context),
                  onSplit: () => context.push(AppRoutes.split),
                )
              else ...<Widget>[
                ProgressCard(model: model, footer: _footer(model, clock, now)),
                SizedBox(height: space.sectionGap),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        AppTexts.homeTodayTitle,
                        style: context.rbText.h3,
                      ),
                    ),
                    TextButton(
                      key: const Key('home_see_all'),
                      onPressed: () => context.go(AppRoutes.tasks),
                      child: const Text(AppTexts.homeSeeAll),
                    ),
                  ],
                ),
                SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (shown.isEmpty)
                          Padding(
                            padding: EdgeInsets.all(space.lg),
                            child: Text(
                              AppTexts.homeAllOpenDone,
                              textAlign: TextAlign.center,
                              style: context.rbText.small,
                            ),
                          ),
                        for (int i = 0; i < shown.length; i++) ...<Widget>[
                          if (i > 0)
                            Divider(height: 1, color: context.rbColors.border),
                          card(shown[i]),
                        ],
                      ],
                    ),
                  ),
                ),
                if (offline) const AiOfflineCard(),
                SizedBox(height: space.sectionGap),
                Semantics(
                  header: true,
                  child: Text(AppTexts.homeWeekTitle, style: context.rbText.h3),
                ),
                SizedBox(height: space.sm),
                WeekSummaryGrid(summary: ref.watch(homeWeekSummaryProvider)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _footer(TodayModel model, DayClock clock, DateTime now) {
    if (model.dueTodayTotal == 0) {
      return AppTexts.homeNoTaskToday;
    }
    if (model.dueTodayDone >= model.dueTodayTotal) {
      return AppTexts.homeAffirmationAllDone;
    }
    String two(int v) => v.toString().padLeft(2, '0');
    final Task? next = model.nextTask(
      today: clock.displayDate(now),
      nowTime: '${two(now.hour)}:${two(now.minute)}',
      dayStartHour: clock.dayStartHour,
    );
    if (next == null) {
      return AppTexts.homeAffirmationProgress;
    }
    final String? time = next.startTime ?? next.dueTime;
    return AppTexts.homeNextTask(
      next.title,
      time == null ? null : TaskLabels.time(time),
    );
  }

  /// Tarik untuk menyegarkan (Architecture 6.1): satu putaran sinkron,
  /// dengan kabar ramah bila belum berhasil.
  Future<void> _refresh() async {
    final SyncReport? report = await ref
        .read(syncControllerProvider.notifier)
        .refresh();
    if (!mounted || report == null) {
      return;
    }
    final String? message = switch (report.outcome) {
      SyncOutcome.offline => AppTexts.syncOffline,
      SyncOutcome.rateLimited => AppTexts.syncPaused,
      SyncOutcome.failed || SyncOutcome.blocked => AppTexts.syncFailed,
      SyncOutcome.synced || SyncOutcome.sessionEnded => null,
    };
    if (message != null) {
      Snack.show(context, message);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.displayDate,
    required this.name,
    required this.onOpenSettings,
  });

  final String displayDate;
  final String? name;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final String? userName = name;
    // Mockup 8: nama saja sebagai judul; tanpa nama tetap sapaan umum.
    final String greeting = (userName == null || userName.trim().isEmpty)
        ? AppTexts.homeGreeting
        : userName.trim();

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(HomeLabels.dateCaption(displayDate), style: text.small),
              Semantics(header: true, child: Text(greeting, style: text.h2)),
            ],
          ),
        ),
        const HomeSearchField(),
        const InboxBellButton(),
        KeyedSubtree(
          key: const Key('settings_button'),
          child: HomeAvatar(name: userName, onTap: onOpenSettings),
        ),
      ],
    );
  }
}
