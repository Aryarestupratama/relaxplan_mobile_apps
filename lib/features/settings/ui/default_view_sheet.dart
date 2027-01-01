import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/schedule/ui/view_option_card.dart';
import 'package:relaxplan/features/settings/state/matrix_method_gate.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Nama pilihan untuk baris Pengaturan dan kartu sheet.
String defaultViewLabel(ViewOption option) {
  switch (option) {
    case ViewOption.eisenhower:
      return AppTexts.viewEisenhowerLabel;
    case ViewOption.kanban:
      return AppTexts.viewKanbanLabel;
    case ViewOption.schedule:
    case ViewOption.list:
      return AppTexts.viewScheduleLabel;
  }
}

/// Membuka sheet \"Tampilan Jadwal\" dari Pengaturan (TASK-P135): memilih
/// tampilan yang terbuka pertama kali saat tab Jadwal dibuka. Hanya
/// memengaruhi tab Jadwal, bukan Beranda. Eisenhower butuh cara menilai
/// \"Penting & mendesak\"; bila masih level, Cara menilai prioritas dibuka
/// lebih dulu dan pilihan tidak disimpan bila pengguna kembali tanpa
/// menyimpannya.
Future<void> showDefaultViewSheet(BuildContext context) async {
  final ProviderContainer container = ProviderScope.containerOf(context);
  final GoRouter router = GoRouter.of(context);
  final ViewOption initial = ViewOption.fromDefaultView(
    container.read(settingsProvider).value?.defaultView,
  );
  final ViewOption? picked = await AppBottomSheet.show<ViewOption>(
    context,
    title: AppTexts.settingsScheduleViewTitle,
    builder: (_) => _DefaultViewBody(initial: initial),
  );
  if (picked == null || picked == initial) {
    return;
  }
  if (picked == ViewOption.eisenhower &&
      !await ensureMatrixMethod(router, container)) {
    return;
  }
  final bool ok = await container
      .read(settingsActionsProvider)
      .setDefaultView(picked.defaultViewValue ?? '');
  if (!ok && context.mounted) {
    Snack.show(context, AppTexts.settingsSaveFailed);
  }
}

class _DefaultViewBody extends StatefulWidget {
  const _DefaultViewBody({required this.initial});

  final ViewOption initial;

  @override
  State<_DefaultViewBody> createState() => _DefaultViewBodyState();
}

class _DefaultViewBodyState extends State<_DefaultViewBody> {
  late ViewOption _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(AppTexts.settingsScheduleViewIntro, style: text.small),
                  SizedBox(height: space.md),
                  _card(
                    ViewOption.schedule,
                    const Key('default_view_schedule'),
                    RbIcons.viewWeek,
                    AppTexts.viewScheduleHint,
                    badge: AppTexts.settingsScheduleViewBadge,
                  ),
                  SizedBox(height: space.sm),
                  _card(
                    ViewOption.eisenhower,
                    const Key('default_view_eisenhower'),
                    RbIcons.viewEisenhower,
                    AppTexts.viewEisenhowerHint,
                  ),
                  SizedBox(height: space.sm),
                  _card(
                    ViewOption.kanban,
                    const Key('default_view_kanban'),
                    RbIcons.viewKanban,
                    AppTexts.viewKanbanHint,
                  ),
                  SizedBox(height: space.md),
                  SurfaceCard(
                    color: colors.surfaceAlt,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(RbIcons.info, size: RbSize.iconSmall),
                        SizedBox(width: space.sm),
                        Expanded(
                          child: Text(
                            AppTexts.settingsScheduleViewInfo,
                            style: text.small,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: space.lg),
          TapShrink(
            child: FilledButton(
              key: const Key('default_view_save'),
              onPressed: () => Navigator.of(context).pop(_selected),
              child: const Text(AppTexts.settingsScheduleViewSave),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(
    ViewOption option,
    Key key,
    IconData icon,
    String hint, {
    String? badge,
  }) {
    return ViewOptionCard(
      key: key,
      icon: icon,
      iconBackground: context.rbColors.soft,
      title: defaultViewLabel(option),
      hint: hint,
      badge: badge,
      selected: _selected == option,
      onTap: () => setState(() => _selected = option),
    );
  }
}
