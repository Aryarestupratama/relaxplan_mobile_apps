import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/inbox/data/inbox_filter.dart';
import 'package:relaxplan/features/inbox/data/inbox_group.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/state/inbox_actions.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';
import 'package:relaxplan/features/inbox/ui/notification_row.dart';
import 'package:relaxplan/features/inbox/ui/notification_swipe.dart';
import 'package:relaxplan/features/inbox/ui/notifications_off_view.dart';
import 'package:relaxplan/features/inbox/ui/snooze_sheet.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/task_group_card.dart';

/// Notifikasi (SCR-P33, FR-P027): riwayat pengingat lokal 30 hari terakhir
/// dengan aksi Tunda dan Hapus. Sepenuhnya lokal (dibaca dari basis data
/// perangkat, tidak disinkron), jadi tanpa status offline. Pengingat tidur
/// ikut tampil, maka layar memuat catatan gaya hidup bila ada (RULE-P046).
/// Notifikasi (SCR-P33, FR-P027, mockup 31): riwayat pengingat lokal 30 hari
/// terakhir, dikelompokkan per hari ("Hari ini", "Kemarin") dan disaring
/// lewat tab Semua, Tugas, Istirahat. Tunda dan Hapus muncul saat baris
/// digeser (atau lewat aksi TalkBack). Sepenuhnya lokal (dibaca dari basis
/// data perangkat, tidak disinkron), jadi tanpa status offline. Pengingat
/// tidur ikut tampil, maka layar memuat catatan gaya hidup bila ada
/// (RULE-P046).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen>
    with WidgetsBindingObserver {
  InboxFilter _filter = InboxFilter.all;

  /// "Nanti saja" pada kartu Notifikasi belum aktif (mockup 46): riwayat
  /// tampil untuk kunjungan ini saja; tidak disimpan.
  bool _offDismissed = false;

  /// ID baris yang sedang digeser terbuka; paling banyak satu.
  String? _openId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Membuang riwayat lebih dari 30 hari saat layar dibuka.
    unawaited(ref.read(inboxActionsProvider).purge());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Kembali dari pengaturan HP: baca ulang status notifikasi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationsEnabledProvider);
    }
  }

  Future<void> _openSystemSettings() async {
    final bool opened = await ref
        .read(reminderPermissionsProvider)
        .openNotificationSettings();
    if (!opened && mounted) {
      Snack.show(context, AppTexts.notifOffOpenFailed);
    }
  }

  Future<void> _open(InboxItem item) async {
    // Ketukan pertama pada daftar yang punya baris terbuka hanya menutupnya.
    if (_openId != null) {
      setState(() => _openId = null);
      return;
    }
    unawaited(ref.read(inboxActionsProvider).markRead(item));
    final String? taskId = item.taskId;
    if (taskId != null) {
      await context.push(AppRoutes.taskDetailPath(taskId));
    } else if (ReminderPayload.eventIdOf(item.payload) != null) {
      await context.push(AppRoutes.events);
    }
  }

  void _setRevealed(InboxItem item, bool revealed) {
    setState(() {
      if (revealed) {
        _openId = item.id;
      } else if (_openId == item.id) {
        _openId = null;
      }
    });
  }

  Future<void> _snooze(InboxItem item) async {
    final SnoozeOption? option = await SnoozeSheet.show(context);
    if (option == null || !mounted) {
      return;
    }
    final DateTime? until = await ref
        .read(inboxActionsProvider)
        .snooze(item, option);
    if (!mounted) {
      return;
    }
    Snack.show(
      context,
      until == null
          ? AppTexts.inboxSnoozeFailed
          : InboxLabels.snoozedDone(until, ref.read(clockProvider)()),
    );
  }

  Future<void> _delete(InboxItem item) async {
    final InboxActions actions = ref.read(inboxActionsProvider);
    final bool ok = await actions.delete(item);
    if (!mounted) {
      return;
    }
    if (!ok) {
      Snack.show(context, AppTexts.inboxDeleteFailed);
      return;
    }
    Snack.show(
      context,
      AppTexts.inboxDeleted,
      actionLabel: AppTexts.undo,
      onAction: () => unawaited(_restore(actions, item)),
    );
  }

  Future<void> _restore(InboxActions actions, InboxItem item) async {
    final bool ok = await actions.restore(item);
    if (!ok && mounted) {
      Snack.show(context, AppTexts.inboxRestoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<InboxItem>> items = ref.watch(inboxItemsProvider);
    final bool notificationsOff =
        !_offDismissed &&
        ref.watch(notificationsEnabledProvider).value == false;

    if (notificationsOff) {
      return Scaffold(
        backgroundColor: context.rbColors.surfaceAlt,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(unread: false, onMarkAllRead: () {}),
              Expanded(
                child: NotificationsOffView(
                  onOpenSettings: () => unawaited(_openSystemSettings()),
                  onLater: () => setState(() => _offDismissed = true),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.rbColors.surfaceAlt,
      body: SafeArea(
        child: items.when(
          // Data lokal tampil seketika; tanpa spinner penuh layar.
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stackTrace) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(unread: false, onMarkAllRead: () {}),
              Padding(
                padding: EdgeInsets.all(context.rbSpace.screenPadding),
                child: ErrorAlert(
                  icon: RbIcons.errorField,
                  message: AppTexts.inboxLoadFailed,
                  onRetry: () => ref.invalidate(inboxRowsProvider),
                ),
              ),
            ],
          ),
          data: _buildBody,
        ),
      ),
    );
  }

  Widget _buildBody(List<InboxItem> items) {
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final DayClock dayClock = ref.watch(dayClockProvider);
    final bool hasUnread = InboxItem.unreadCount(items, now) > 0;

    final Widget header = _Header(
      unread: hasUnread,
      onMarkAllRead: () =>
          unawaited(ref.read(inboxActionsProvider).markAllRead()),
    );

    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          const Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: RbIcons.bell,
                  title: AppTexts.inboxEmptyTitle,
                  message: AppTexts.inboxEmptyMessage,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final List<InboxItem> shown = _filter.apply(items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        header,
        Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.sm,
            space.screenPadding,
            space.sm,
          ),
          child: _Tabs(
            selected: _filter,
            onChanged: (InboxFilter value) => setState(() {
              _filter = value;
              _openId = null;
            }),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? const Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      icon: RbIcons.bell,
                      title: AppTexts.inboxEmptyTitle,
                      message: AppTexts.inboxTabEmptyMessage,
                    ),
                  ),
                )
              : _buildList(shown, now, dayClock),
        ),
      ],
    );
  }

  Widget _buildList(List<InboxItem> shown, DateTime now, DayClock dayClock) {
    final space = context.rbSpace;
    final text = context.rbText;
    final List<InboxGroup> groups = InboxGroup.build(shown, now, dayClock);

    final List<Widget> children = <Widget>[];
    for (final InboxGroup group in groups) {
      children.add(
        Padding(
          padding: EdgeInsets.only(top: space.sm, bottom: space.sm),
          child: Semantics(
            header: true,
            child: Text(
              InboxLabels.groupTitle(group),
              style: text.caption.copyWith(color: context.rbColors.primary),
            ),
          ),
        ),
      );
      children.add(
        TaskGroupCard(
          children: <Widget>[
            for (final InboxItem item in group.items)
              NotificationSwipe(
                flat: true,
                key: ValueKey<String>('inbox_row_${item.id}'),
                revealed: _openId == item.id,
                onRevealedChanged: (bool value) => _setRevealed(item, value),
                onSnooze: () => unawaited(_snooze(item)),
                onDelete: () => unawaited(_delete(item)),
                snoozeSemantics: AppTexts.inboxSnoozeItem(item.title),
                deleteSemantics: AppTexts.inboxDeleteItem(item.title),
                primaryBackground: context.rbColors.surfaceAlt,
                deleteBackground: context.rbColors.danger,
                deleteColor: context.rbColors.onPrimary,
                child: NotificationRow(
                  item: item,
                  now: now,
                  onOpen: () => unawaited(_open(item)),
                ),
              ),
          ],
        ),
      );
    }
    children.add(
      Padding(
        padding: EdgeInsets.only(top: space.sm),
        child: Text(
          AppTexts.inboxFooter,
          textAlign: TextAlign.center,
          style: text.small,
        ),
      ),
    );
    children.add(
      Padding(
        padding: EdgeInsets.symmetric(vertical: space.sm),
        child: Text(
          AppTexts.inboxRetentionNote,
          textAlign: TextAlign.center,
          style: text.caption,
        ),
      ),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        0,
        space.screenPadding,
        space.screenPadding,
      ),
      children: children,
    );
  }
}

/// Kepala layar (mockup 31): panah kembali dengan "Tandai semua dibaca" di
/// kanan (hanya bila ada yang belum dibaca), lalu judul di bawahnya.
class _Header extends StatelessWidget {
  const _Header({required this.unread, required this.onMarkAllRead});

  final bool unread;
  final VoidCallback onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.fromLTRB(space.sm, space.sm, space.sm, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                key: const Key('inbox_back_button'),
                tooltip: AppTexts.back,
                constraints: const BoxConstraints(
                  minWidth: RbSize.touchTarget,
                  minHeight: RbSize.touchTarget,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(RbIcons.back, color: colors.primary),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: unread
                      ? TextButton(
                          key: const Key('inbox_mark_all_read'),
                          onPressed: onMarkAllRead,
                          child: Text(
                            AppTexts.inboxMarkAllRead,
                            style: context.rbText.small.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: space.screenPadding - space.sm),
            child: Semantics(
              header: true,
              child: Text(AppTexts.inboxTitle, style: context.rbText.h2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab Semua, Tugas, Istirahat dalam pil putih; yang aktif berlatar navy.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onChanged});

  final InboxFilter selected;
  final ValueChanged<InboxFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    Widget tab(InboxFilter value, String label) {
      final bool active = value == selected;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          inMutuallyExclusiveGroup: true,
          child: Material(
            color: active ? colors.primary : Colors.transparent,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onChanged(value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: context.rbText.small.copyWith(
                        color: active ? colors.onPrimary : colors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(context.rbSpace.xs),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: RbRadius.pill,
      ),
      child: Row(
        children: <Widget>[
          tab(InboxFilter.all, AppTexts.inboxTabAll),
          tab(InboxFilter.tasks, AppTexts.inboxTabTasks),
          tab(InboxFilter.rest, AppTexts.inboxTabRest),
        ],
      ),
    );
  }
}
