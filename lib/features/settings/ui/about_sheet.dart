import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Sheet "Tentang Relaxplan": nama, versi, dan satu kalimat tentang akun.
abstract final class AboutSheet {
  static Future<void> show(BuildContext context, {required String version}) {
    return AppBottomSheet.show<void>(
      context,
      title: AppTexts.appName,
      builder: (sheetContext) {
        final space = sheetContext.rbSpace;
        final text = sheetContext.rbText;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            0,
            space.screenPadding,
            space.screenPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AppTexts.settingsAboutVersion(version), style: text.body),
              SizedBox(height: space.sm),
              Text(AppTexts.settingsAboutBody, style: text.small),
            ],
          ),
        );
      },
    );
  }
}
