import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/settings/state/matrix_method_gate.dart';
import 'package:relaxplan/features/schedule/ui/view_option_card.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Membuka sheet "Pilih tampilan" (SCR-P26, mockup 16 dan 20). Pilihan hanya
/// disorot di sheet; tampilan berganti setelah "Terapkan tampilan". Bila
/// hasilnya tampilan lain dari [current], rute Jadwal diganti ke tampilan
/// itu. Memakai `replace` agar layar di bawahnya (mis. Beranda) tetap ada.
///
/// [highlight] dipakai bila pemanggil Eisenhower atau Kanban: pilihan itu
/// disorot, dan memilih Jadwal atau Daftar selalu berpindah layar.
Future<void> showViewPicker(
  BuildContext context, {
  required ScheduleView current,
  ViewOption? highlight,
}) async {
  final ScheduleView? picked = await AppBottomSheet.show<ScheduleView>(
    context,
    title: AppTexts.viewPickerTitle,
    builder: (_) => _ViewOptions(current: current, highlight: highlight),
  );
  if (picked == null ||
      (highlight == null && picked == current) ||
      !context.mounted) {
    return;
  }
  context.replace(AppRoutes.tasksPath(view: picked.query));
}

class _ViewOptions extends StatefulWidget {
  const _ViewOptions({required this.current, this.highlight});

  final ScheduleView current;
  final ViewOption? highlight;

  @override
  State<_ViewOptions> createState() => _ViewOptionsState();
}

class _ViewOptionsState extends State<_ViewOptions> {
  late ViewOption _selected = widget.highlight ?? ViewOption.of(widget.current);

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  _card(
                    ViewOption.list,
                    const Key('view_option_list'),
                    RbIcons.viewList,
                    colors.soft,
                    AppTexts.viewListLabel,
                    AppTexts.viewListHint,
                  ),
                  Divider(height: space.sm, color: colors.hairline),
                  _card(
                    ViewOption.schedule,
                    const Key('view_option_schedule'),
                    RbIcons.viewWeek,
                    colors.soft,
                    AppTexts.viewScheduleLabel,
                    AppTexts.viewScheduleHint,
                  ),
                  Divider(height: space.sm, color: colors.hairline),
                  _card(
                    ViewOption.eisenhower,
                    const Key('view_option_eisenhower'),
                    RbIcons.viewEisenhower,
                    colors.soft,
                    AppTexts.viewEisenhowerLabel,
                    AppTexts.viewEisenhowerHint,
                  ),
                  Divider(height: space.sm, color: colors.hairline),
                  _card(
                    ViewOption.kanban,
                    const Key('view_option_kanban'),
                    RbIcons.viewKanban,
                    colors.soft,
                    AppTexts.viewKanbanLabel,
                    AppTexts.viewKanbanHint,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: space.lg),
          FilledButton(
            key: const Key('view_apply'),
            onPressed: _apply,
            child: const Text(AppTexts.viewApply),
          ),
        ],
      ),
    );
  }

  Widget _card(
    ViewOption option,
    Key key,
    IconData icon,
    Color background,
    String title,
    String hint,
  ) {
    return ViewOptionCard(
      key: key,
      icon: icon,
      iconBackground: background,
      title: title,
      hint: hint,
      flat: true,
      selected: _selected == option,
      onTap: option.available ? () => setState(() => _selected = option) : null,
    );
  }

  void _apply() {
    if (_selected == widget.highlight) {
      // Sudah di tampilan itu (Eisenhower atau Kanban): cukup tutup.
      Navigator.of(context).pop();
      return;
    }
    if (_selected == ViewOption.kanban) {
      // Kanban adalah layar sendiri, bukan salah satu ScheduleView.
      final GoRouter router = GoRouter.of(context);
      Navigator.of(context).pop();
      unawaited(router.push<void>(AppRoutes.kanban));
      return;
    }
    if (_selected == ViewOption.eisenhower) {
      // Eisenhower butuh cara menilai "Penting & mendesak": bila masih
      // level, Cara menilai prioritas dibuka lebih dulu.
      final GoRouter router = GoRouter.of(context);
      final ProviderContainer container = ProviderScope.containerOf(context);
      Navigator.of(context).pop();
      unawaited(_openEisenhower(router, container));
      return;
    }
    Navigator.of(context).pop(_selected.resolve(widget.current));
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
