import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_space.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';

/// Layar galat saat konfigurasi build tidak valid. [reason] hanya
/// ditampilkan pada flavor dev.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    const RbSpace space = RbSpace.standard;
    final String? detail = reason;
    final ThemeData theme = RbTheme.light();

    return MaterialApp(
      title: AppTexts.appName,
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(space.guestPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppTexts.configErrorTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: space.sm),
                Text(
                  AppTexts.configErrorBody,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                if (detail != null) ...<Widget>[
                  SizedBox(height: space.lg),
                  Text(
                    detail,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
