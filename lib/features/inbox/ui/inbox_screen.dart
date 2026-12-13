import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/state/inbox_actions.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';
import 'package:relaxplan/features/inbox/ui/notification_row.dart';
import 'package:relaxplan/features/inbox/ui/snooze_sheet.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Notifikasi (SCR-P33, FR-P027): riwayat pengingat lokal 30 hari terakhir
/// dengan aksi Tunda dan Hapus. Sepenuhnya lokal (dibaca dari basis data
/// perangkat, tidak disinkron), jadi tanpa status offline. Pengingat tidur
/// ikut tampil, maka layar memuat catatan gaya hidup bila ada (RULE-P046).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  @override
  void initState() {
    super.initState();
    // Membuang riwayat lebih dari 30 hari saat layar dibuka.
    unawaited(ref.read(inboxActionsProvider).purge());
  }

  Future<void> _open(InboxItem item) async {
    unawaited(ref.read(inboxActionsProvider).markRead(item));
    final String? taskId = item.taskId;
    if (taskId != null) {
      await context.push(AppRoutes.taskDetailPath(taskId));
    }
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
    final space = context.rbSpace;
    final AsyncValue<List<InboxItem>> items = ref.watch(inboxItemsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppTexts.inboxTitle)),
      body: SafeArea(
        child: items.when(
          // Data lokal tampil seketika; tanpa spinner penuh layar.
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stackTrace) => Padding(
            padding: EdgeInsets.all(space.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.inboxLoadFailed,
              onRetry: () => ref.invalidate(inboxRowsProvider),
            ),
          ),
          data: _buildList,
        ),
      ),
    );
  }

  Widget _buildList(List<InboxItem> items) {
    if (items.isEmpty) {
      return const Center(
        child: SingleChildScrollView(
          child: EmptyState(
            icon: RbIcons.bell,
            title: AppTexts.inboxEmptyTitle,
            message: AppTexts.inboxEmptyMessage,
          ),
        ),
      );
    }
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final bool hasUnread = InboxItem.unreadCount(items, now) > 0;
    final bool hasSleep = items.any((InboxItem item) => item.isSleep);
    final int head = hasUnread ? 1 : 0;
    final int tail = hasSleep ? 2 : 1;

    return ListView.builder(
      padding: EdgeInsets.all(space.screenPadding),
      itemCount: head + items.length + tail,
      itemBuilder: (BuildContext context, int index) {
        if (index < head) {
          return Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('inbox_mark_all_read'),
              onPressed: () =>
                  unawaited(ref.read(inboxActionsProvider).markAllRead()),
              child: const Text(AppTexts.inboxMarkAllRead),
            ),
          );
        }
        final int position = index - head;
        if (position < items.length) {
          final InboxItem item = items[position];
          return Padding(
            padding: EdgeInsets.only(bottom: space.cardGap),
            child: NotificationRow(
              item: item,
              now: now,
              onOpen: () => unawaited(_open(item)),
              onSnooze: () => unawaited(_snooze(item)),
              onDelete: () => unawaited(_delete(item)),
            ),
          );
        }
        final int footer = position - items.length;
        if (hasSleep && footer == 0) {
          return Padding(
            padding: EdgeInsets.only(bottom: space.cardGap),
            child: const LifestyleNote(),
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: Text(
            AppTexts.inboxRetentionNote,
            textAlign: TextAlign.center,
            style: context.rbText.caption,
          ),
        );
      },
    );
  }
}
