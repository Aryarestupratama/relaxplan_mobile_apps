import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Sheet "Jam awal hari" (FR-P009): satu jam dipilih dari 00.00 sampai
/// 06.00. Jam terpilih dikembalikan lewat `Navigator.pop`.
abstract final class DayStartSheet {
  static Future<int?> show(BuildContext context, {required int currentHour}) {
    return AppBottomSheet.show<int>(
      context,
      title: AppTexts.settingsDayStartSheetTitle,
      builder: (sheetContext) => _DayStartBody(currentHour: currentHour),
    );
  }
}

class _DayStartBody extends StatelessWidget {
  const _DayStartBody({required this.currentHour});

  final int currentHour;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        0,
        space.screenPadding,
        space.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppTexts.settingsDayStartHint,
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.sm),
          for (final int hour in SettingsChoices.dayStartHours)
            ListTile(
              key: Key('day_start_$hour'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: RbSize.touchTarget,
              selected: hour == currentHour,
              selectedColor: colors.primary,
              title: Text(
                AppTexts.settingsDayStartValue(hour),
                style: text.body,
              ),
              trailing: hour == currentHour
                  ? Icon(
                      RbIcons.check,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    )
                  : null,
              onTap: () => Navigator.of(context).pop(hour),
            ),
        ],
      ),
    );
  }
}
