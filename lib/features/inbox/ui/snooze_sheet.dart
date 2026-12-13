import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';

/// Sheet pilihan Tunda (FR-P027). Hasilnya [SnoozeOption] yang dipilih,
/// atau null bila ditutup.
abstract final class SnoozeSheet {
  static Future<SnoozeOption?> show(BuildContext context) {
    return AppBottomSheet.show<SnoozeOption>(
      context,
      title: AppTexts.inboxSnoozeTitle,
      builder: (BuildContext sheetContext) {
        return ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            sheetContext.rbSpace.screenPadding,
            0,
            sheetContext.rbSpace.screenPadding,
            sheetContext.rbSpace.xl,
          ),
          children: <Widget>[
            for (final SnoozeOption option in SnoozeOption.values)
              SettingsTile(
                icon: RbIcons.alarm,
                title: InboxLabels.snoozeOption(option),
                onTap: () => Navigator.of(sheetContext).pop(option),
              ),
          ],
        );
      },
    );
  }
}
