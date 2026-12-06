import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_config_provider.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Layar sementara sampai layar pembuka dan Beranda dibangun.
class StartupPlaceholderScreen extends ConsumerWidget {
  const StartupPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDev = ref.watch(appConfigProvider).flavor.isDev;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(AppTexts.appName, style: textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                AppTexts.startupPlaceholder,
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              if (isDev) ...<Widget>[
                const SizedBox(height: 16),
                Text(AppTexts.devBadge, style: textTheme.labelLarge),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
