import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Jenis isian yang dipilih di sheet "Tambah".
enum AddChoice { task, event }

/// Sheet "Tambah" dari tombol "+" di tab Jadwal: Tugas atau Acara.
/// Mengembalikan null bila ditutup tanpa memilih.
Future<AddChoice?> showAddChoiceSheet(BuildContext context) {
  return AppBottomSheet.show<AddChoice>(
    context,
    builder: (BuildContext sheetContext) {
      final space = sheetContext.rbSpace;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                AppTexts.addSheetTitle,
                style: sheetContext.rbText.h3,
              ),
            ),
            SizedBox(height: space.sm),
            Material(
              color: sheetContext.rbColors.pageBg,
              borderRadius: RbRadius.card,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: space.md),
                child: Column(
                  children: <Widget>[
                    _ChoiceRow(
                      key: const Key('add_choice_task'),
                      icon: RbIcons.ruleMet,
                      title: AppTexts.addSheetTask,
                      subtitle: AppTexts.addSheetTaskHint,
                      onTap: () =>
                          Navigator.of(sheetContext).pop(AddChoice.task),
                    ),
                    Divider(
                      height: RbSize.borderWidth,
                      color: sheetContext.rbColors.hairline,
                    ),
                    _ChoiceRow(
                      key: const Key('add_choice_event'),
                      icon: RbIcons.calendar,
                      title: AppTexts.addSheetEvent,
                      subtitle: AppTexts.addSheetEventHint,
                      onTap: () =>
                          Navigator.of(sheetContext).pop(AddChoice.event),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.md),
          child: Row(
            children: <Widget>[
              Container(
                width: RbSize.circleButton,
                height: RbSize.circleButton,
                decoration: BoxDecoration(
                  color: colors.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: context.rbText.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(subtitle, style: context.rbText.caption),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              Icon(
                RbIcons.chevronRight,
                size: RbSize.iconSmall,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
