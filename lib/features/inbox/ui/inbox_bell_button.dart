import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';

/// Lonceng di bar atas Beranda dan Jadwal yang membuka Kotak Notifikasi (SCR-P33),
/// dengan lencana jumlah belum dibaca. Lencana memakai `primary`, bukan
/// merah (RULE-P052), dan jumlahnya juga ada di label aksesibilitas.
class InboxBellButton extends ConsumerWidget {
  const InboxBellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final int unread = ref.watch(inboxUnreadCountProvider);

    return IconButton(
      key: const Key('inbox_button'),
      tooltip: unread > 0
          ? AppTexts.inboxOpenUnread(unread)
          : AppTexts.inboxOpen,
      constraints: const BoxConstraints(
        minWidth: RbSize.touchTarget,
        minHeight: RbSize.touchTarget,
      ),
      onPressed: () => unawaited(context.push(AppRoutes.notifications)),
      icon: Badge(
        isLabelVisible: unread > 0,
        backgroundColor: colors.primary,
        textColor: colors.onPrimary,
        label: Text('$unread'),
        child: const Icon(RbIcons.bell),
      ),
    );
  }
}
