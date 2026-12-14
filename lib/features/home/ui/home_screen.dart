import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/sync/sync_report.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/home/state/home_providers.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/features/home/ui/ai_hint_card.dart';
import 'package:relaxplan/features/home/ui/category_tile.dart';
import 'package:relaxplan/features/home/ui/done_section.dart';
import 'package:relaxplan/features/home/ui/home_avatar.dart';
import 'package:relaxplan/features/home/ui/home_empty_view.dart';
import 'package:relaxplan/features/home/ui/home_header_button.dart';
import 'package:relaxplan/features/home/ui/home_labels.dart';
import 'package:relaxplan/features/home/ui/in_progress_carousel.dart';
import 'package:relaxplan/features/home/ui/progress_card.dart';
import 'package:relaxplan/features/home/ui/reminder_hint_card.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_controller.dart';
import 'package:relaxplan/features/search/ui/search_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_display.dart';
import 'package:relaxplan/features/sync/ui/offline_banner.dart';
import 'package:relaxplan/features/sync/ui/sync_status_chip.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Beranda (SCR-P09, FR-P007): sapaan, progres harian, "Sedang
/// dikerjakan", pintasan kategori, dan daftar tugas hari ini dalam tab
/// status. Semua data dibaca dari basis data lokal, jadi layar bekerja
/// penuh tanpa internet. "Hari" mengikuti jam awal hari (FR-P009).
/// Status sinkron tampil halus lewat `SyncStatusChip`; bila putaran
/// sinkron terakhir tidak menjangkau server, `OfflineBanner` muncul sampai
/// ditutup (Design bagian 4, TASK-P035). Tombol Tambah tugas dan pintu ke
/// Fokus ada di navigasi bawah (TASK-P072).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _status = TaskStatus.todo;
  bool _doneExpanded = false;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<TodayModel> today = ref.watch(todayModelProvider);
    final space = context.rbSpace;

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
    final List<Category> categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final Map<String, Category> categoryMap = ref.watch(categoryMapProvider);
    final Map<String, int> counts = ref.watch(categoryTaskCountsProvider);
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );

    Widget card(Task task) {
      final String? categoryId = task.categoryId;
      return Padding(
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: TaskCard(
          task: task,
          category: categoryId == null ? null : categoryMap[categoryId],
          clock: clock,
          now: now,
          onToggleDone: () => toggleTaskDone(context, ref, task),
          subtaskProgress: progress[task.id],
          onOpen: () => context.push(AppRoutes.taskDetailPath(task.id)),
          onReschedule: () => openTaskForm(context, task: task),
          todayContext: true,
        ),
      );
    }

    final List<Task> shown = model.forStatus(_status);
    // Keadaan kosong mengikuti mockup 7: kartu progres 0/0, lalu panel dan
    // dua tombol; kartu ajakan AI dan judul daftar disembunyikan, kategori
    // hanya bila belum ada tugas sama sekali (OQ-P49).
    final bool blank = model.listIsEmpty;
    // Pintasan kategori tetap tampil bila ada tugas di kategori mana pun
    // (mis. tugas tanpa tenggat); hanya disembunyikan saat benar-benar kosong.
    final bool hasCategoryTasks = counts.values.any((int c) => c > 0);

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
          _Header(
            displayDate: clock.displayDate(now),
            name: ref.watch(userDisplayNameProvider),
            onOpenAi: () => context.push(AppRoutes.split),
            onOpenSettings: () => context.push(AppRoutes.settings),
          ),
          SizedBox(height: space.sm),
          // Tombol cari di baris ini, bukan di bar atas yang sudah berisi tiga
          // ikon. Wrap: pada teks besar tombol turun ke baris berikutnya.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              SyncStatusChip(display: ref.watch(syncDisplayProvider)),
              const SearchButton(),
            ],
          ),
          SizedBox(height: space.sectionGap),
          if (ref.watch(offlineBannerVisibleProvider)) ...<Widget>[
            OfflineBanner(
              onDismiss: () =>
                  ref.read(offlineBannerDismissedProvider.notifier).dismiss(),
            ),
            SizedBox(height: space.sectionGap),
          ],
          if (ref.watch(reminderHintVisibleProvider)) ...<Widget>[
            ReminderHintCard(
              onAction: () => context.push(AppRoutes.reminders),
              onClose: () =>
                  ref.read(reminderHintDismissedProvider.notifier).dismiss(),
            ),
            SizedBox(height: space.sectionGap),
          ],
          if (model.hasDueToday || blank) ...<Widget>[
            ProgressCard(model: model),
            SizedBox(height: space.sectionGap),
          ],
          if (!blank) ...<Widget>[
            AiHintCard(onAction: () => context.push(AppRoutes.split)),
            SizedBox(height: space.sectionGap),
          ],
          if (model.inProgress.isNotEmpty) ...<Widget>[
            const _SectionTitle(AppTexts.homeInProgressTitle),
            SizedBox(height: space.sm),
            InProgressCarousel(
              tasks: model.inProgress,
              categories: categoryMap,
              progress: progress,
              onOpen: (Task task) =>
                  context.push(AppRoutes.taskDetailPath(task.id)),
              onStartFocus: (Task task) =>
                  context.push(AppRoutes.focusPath(taskId: task.id)),
            ),
            SizedBox(height: space.sectionGap),
          ],
          if (categories.isNotEmpty &&
              (!blank || hasCategoryTasks)) ...<Widget>[
            // Mockup B tanpa judul; label tetap untuk pembaca layar.
            Semantics(
              container: true,
              label: AppTexts.homeCategoriesTitle,
              child: _CategoryRow(categories: categories, counts: counts),
            ),
            SizedBox(height: space.sectionGap),
          ],
          if (!blank) ...<Widget>[
            Row(
              children: <Widget>[
                const Expanded(child: _SectionTitle(AppTexts.homeTodayTitle)),
                IconButton(
                  key: const Key('home_see_all'),
                  tooltip: AppTexts.homeSeeAll,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: () => context.push(
                    AppRoutes.tasksPath(view: AppRoutes.viewList),
                  ),
                  icon: const Icon(RbIcons.viewList),
                ),
              ],
            ),
            SizedBox(height: space.sm),
          ],
          if (blank)
            HomeEmptyView(
              onAddTask: () => openTaskForm(context),
              onSplit: () => context.push(AppRoutes.split),
            )
          else ...<Widget>[
            AppSegmentedControl<int>(
              segments: <AppSegment<int>>[
                AppSegment<int>(
                  value: TaskStatus.todo,
                  label: AppTexts.homeStatusTab(
                    AppTexts.statusTodo,
                    model.todo.length,
                  ),
                ),
                AppSegment<int>(
                  value: TaskStatus.doing,
                  label: AppTexts.homeStatusTab(
                    AppTexts.statusDoing,
                    model.doing.length,
                  ),
                ),
                AppSegment<int>(
                  value: TaskStatus.done,
                  label: AppTexts.homeStatusTab(
                    AppTexts.statusDone,
                    model.done.length,
                  ),
                ),
              ],
              selected: _status,
              onChanged: (int value) => setState(() => _status = value),
            ),
            SizedBox(height: space.md),
            if (shown.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: space.lg),
                child: Text(
                  HomeLabels.tabEmpty(_status),
                  textAlign: TextAlign.center,
                  style: context.rbText.small,
                ),
              )
            else
              for (final Task task in shown) card(task),
            // Baris lipat tugas selesai di bawah tab lain (mockup B, OQ-P47).
            if (_status != TaskStatus.done && model.done.isNotEmpty)
              DoneSection(
                count: model.done.length,
                expanded: _doneExpanded,
                onToggle: () => setState(() => _doneExpanded = !_doneExpanded),
                children: <Widget>[
                  for (final Task task in model.done) card(task),
                ],
              ),
          ],
        ],
      ),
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
    required this.onOpenAi,
    required this.onOpenSettings,
  });

  final String displayDate;
  final String? name;
  final VoidCallback onOpenAi;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final colors = context.rbColors;
    final String? userName = name;
    final String greeting = (userName == null || userName.trim().isEmpty)
        ? AppTexts.homeGreeting
        : AppTexts.homeGreetingNamed(userName.trim());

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
        HomeHeaderButton(
          key: const Key('home_ai_button'),
          tooltip: AppTexts.splitTitle,
          onTap: onOpenAi,
          child: Icon(
            RbIcons.ai,
            size: RbSize.iconSmall,
            color: colors.primary,
          ),
        ),
        const InboxBellButton(),
        HomeAvatar(
          key: const Key('settings_button'),
          name: userName,
          onTap: onOpenSettings,
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(title, style: context.rbText.h3),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.categories, required this.counts});

  final List<Category> categories;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final Category category in categories)
              Padding(
                padding: EdgeInsets.only(right: space.cardGap),
                child: CategoryTile(
                  category: category,
                  count: counts[category.id] ?? 0,
                  onTap: () => context.push(
                    AppRoutes.tasksPath(categoryId: category.id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
