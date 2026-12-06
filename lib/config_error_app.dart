import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Layar galat saat konfigurasi build tidak valid. [reason] hanya
/// ditampilkan pada flavor dev.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({super.key, this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    final String? detail = reason;
    return MaterialApp(
      title: AppTexts.appName,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppTexts.configErrorTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(AppTexts.configErrorBody, textAlign: TextAlign.center),
                if (detail != null) ...<Widget>[
                  const SizedBox(height: 16),
                  Text(detail, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
