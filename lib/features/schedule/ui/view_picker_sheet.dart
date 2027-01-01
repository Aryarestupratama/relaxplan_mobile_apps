import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/settings/state/matrix_method_gate.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';

/// Membuka menu "Pilih tampilan" (SCR-P26) di kanan atas. Mengetuk satu
/// pilihan langsung menerapkannya. Bila hasilnya tampilan lain dari [current],
/// rute Jadwal diganti ke tampilan itu. Memakai `replace` agar layar di
/// bawahnya (mis. Beranda) tetap ada.
///
/// [highlight] dipakai bila pemanggil Eisenhower atau Kanban: pilihan itu
/// disorot, dan memilih Jadwal atau Daftar selalu berpindah layar.
Future<void> showViewPicker(
  BuildContext context, {
  required ScheduleView current,
  ViewOption? highlight,
}) async {
  final ScheduleView? picked = await showAppDialog<ScheduleView>(
    context: context,
    builder: (_) => _ViewMenu(current: current, highlight: highlight),
  );
  if (picked == null ||
      (highlight == null && picked == current) ||
      !context.mounted) {
    return;
  }
  context.replace(AppRoutes.tasksPath(view: picked.query));
}

class _ViewMenu extends StatelessWidget {
  const _ViewMenu({required this.current, this.highlight});

  final ScheduleView current;
  final ViewOption? highlight;

  static const double _width = 220;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final ViewOption active = highlight ?? ViewOption.of(current);

    Widget item(ViewOption option, IconData icon, String label) {
      final bool selected = option == active;
      return Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? colors.soft : colors.card,
          borderRadius: RbRadius.card,
          child: InkWell(
            key: Key('view_option_${option.name}'),
            borderRadius: RbRadius.card,
            onTap: () => _pick(context, option),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: space.md),
                child: Row(
                  children: <Widget>[
                    Icon(icon, size: RbSize.iconSmall, color: colors.primary),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Text(
                        label,
                        style: context.rbText.small.copyWith(
                          color: colors.text,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(
                        RbIcons.check,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            kToolbarHeight,
            space.screenPadding,
            space.screenPadding,
          ),
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: AppTexts.viewPickerTitle,
            child: Material(
              color: colors.card,
              borderRadius: RbRadius.bubble,
              child: SizedBox(
                width: _width,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(space.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      item(
                        ViewOption.schedule,
                        RbIcons.viewWeek,
                        AppTexts.viewScheduleLabel,
                      ),
                      item(
                        ViewOption.list,
                        RbIcons.viewList,
                        AppTexts.viewListLabel,
                      ),
                      item(
                        ViewOption.kanban,
                        RbIcons.viewKanban,
                        AppTexts.viewKanbanLabel,
                      ),
                      item(
                        ViewOption.eisenhower,
                        RbIcons.viewEisenhower,
                        AppTexts.viewEisenhowerLabel,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _pick(BuildContext context, ViewOption selected) {
    if (selected == highlight) {
      // Sudah di tampilan itu (Eisenhower atau Kanban): cukup tutup.
      Navigator.of(context).pop();
      return;
    }
    if (selected == ViewOption.kanban) {
      // Kanban adalah layar sendiri, bukan salah satu ScheduleView.
      final GoRouter router = GoRouter.of(context);
      Navigator.of(context).pop();
      unawaited(router.push<void>(AppRoutes.kanban));
      return;
    }
    if (selected == ViewOption.eisenhower) {
      // Eisenhower butuh cara menilai "Penting & mendesak": bila masih
      // level, Cara menilai prioritas dibuka lebih dulu.
      final GoRouter router = GoRouter.of(context);
      final ProviderContainer container = ProviderScope.containerOf(context);
      Navigator.of(context).pop();
      unawaited(_openEisenhower(router, container));
      return;
    }
    Navigator.of(context).pop(selected.resolve(current));
  }
}

Future<void> _openEisenhower(
  GoRouter router,
  ProviderContainer container,
) async {
  if (await ensureMatrixMethod(router, container)) {
    await router.push<void>(AppRoutes.eisenhower);
  }
}
