import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';
import 'package:relaxplan/features/search/ui/search_button.dart';

/// Bar atas Jadwal minggu dan bulan: judul "Jadwal", pencarian, "Pilih
/// tampilan", dan lonceng Kotak Notifikasi (mockup 13). Panah kembali hanya muncul bila ada layar di bawahnya.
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
      const SearchButton(),
      ViewPickerButton(current: current),
      const InboxBellButton(),
    ],
  );
}
