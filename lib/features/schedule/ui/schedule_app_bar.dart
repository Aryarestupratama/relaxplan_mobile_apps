import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';

/// Bar atas Jadwal minggu dan bulan: judul "Jadwal", "Acara saya", "Pilih
/// tampilan", dan lonceng Kotak Notifikasi (mockup 18 dan 19). Panah kembali hanya muncul bila ada layar di bawahnya.
AppBar buildScheduleAppBar(BuildContext context, ScheduleView current) {
  return AppBar(
    automaticallyImplyLeading: false,
    leading: Navigator.of(context).canPop()
        ? IconButton(
            tooltip: AppTexts.back,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(RbIcons.back, color: context.rbColors.primary),
          )
        : null,
    title: Semantics(header: true, child: const Text(AppTexts.scheduleTitle)),
    actions: <Widget>[
      IconButton(
        key: const Key('search_button'),
        tooltip: AppTexts.searchOpen,
        onPressed: () => unawaited(context.push(AppRoutes.taskSearch)),
        icon: const Icon(RbIcons.search),
      ),
      IconButton(
        key: const Key('schedule_events_button'),
        tooltip: AppTexts.eventsTitle,
        onPressed: () => unawaited(context.push(AppRoutes.events)),
        icon: const Icon(RbIcons.events),
      ),
      ViewPickerButton(current: current, plain: true),
      const InboxBellButton(),
    ],
  );
}
