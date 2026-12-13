import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Membuka sheet "Pilih tampilan" (SCR-P26) dan, bila pengguna memilih
/// tampilan lain dari [current], mengganti rute Jadwal ke tampilan itu.
/// Memakai `replace` agar layar di bawahnya (mis. Beranda) tetap ada.
Future<void> showViewPicker(
  BuildContext context, {
  required ScheduleView current,
}) async {
  final ScheduleView? picked = await AppBottomSheet.show<ScheduleView>(
    context,
    title: AppTexts.viewPickerTitle,
    builder: (_) => _ViewOptions(current: current),
  );
  if (picked == null || picked == current || !context.mounted) {
    return;
  }
  context.replace(AppRoutes.tasksPath(view: picked.query));
}

class _ViewOptions extends StatelessWidget {
  const _ViewOptions({required this.current});

  final ScheduleView current;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ViewOption(
            optionKey: const Key('view_option_week'),
            icon: RbIcons.viewWeek,
            title: AppTexts.viewWeekLabel,
            hint: AppTexts.viewWeekHint,
            selected: current == ScheduleView.week,
            onTap: () => Navigator.of(context).pop(ScheduleView.week),
          ),
          SizedBox(height: space.sm),
          _ViewOption(
            optionKey: const Key('view_option_month'),
            icon: RbIcons.viewMonth,
            title: AppTexts.viewMonthLabel,
            hint: AppTexts.viewMonthHint,
            selected: current == ScheduleView.month,
            onTap: () => Navigator.of(context).pop(ScheduleView.month),
          ),
          SizedBox(height: space.sm),
          _ViewOption(
            optionKey: const Key('view_option_list'),
            icon: RbIcons.viewList,
            title: AppTexts.viewListLabel,
            hint: AppTexts.viewListHint,
            selected: current == ScheduleView.list,
            onTap: () => Navigator.of(context).pop(ScheduleView.list),
          ),
        ],
      ),
    );
  }
}

class _ViewOption extends StatelessWidget {
  const _ViewOption({
    required this.optionKey,
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final Key optionKey;
  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      key: optionKey,
      button: true,
      selected: selected,
      label: '$title. $hint',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.card,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: RbSize.settingsRowHeight,
          ),
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: selected ? colors.softLavender : colors.surfaceAlt,
            borderRadius: RbRadius.card,
            border: selected
                ? Border.all(
                    color: colors.primary,
                    width: RbSize.borderWidthSelected,
                  )
                : null,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: RbSize.settingsIconBox,
                height: RbSize.settingsIconBox,
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: RbRadius.card,
                ),
                child: Icon(icon, size: RbSize.icon, color: colors.primary),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: text.h3),
                    Text(hint, style: text.small),
                  ],
                ),
              ),
              if (selected) ...<Widget>[
                SizedBox(width: space.sm),
                Icon(RbIcons.check, size: RbSize.icon, color: colors.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
