import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_config_provider.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/startup/ui/design_preview_section.dart';
import 'package:relaxplan/features/startup/ui/dev_category_seed_button.dart';

/// Layar sementara sampai layar pembuka dan Beranda dibangun. Tombol
/// "Buka daftar tugas" menjadi jalan masuk ke Tugas selama itu.
class StartupPlaceholderScreen extends ConsumerWidget {
  const StartupPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDev = ref.watch(appConfigProvider).flavor.isDev;
    final text = context.rbText;
    final space = context.rbSpace;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(space.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(height: space.xl),
              Text(AppTexts.appName, style: text.h1),
              SizedBox(height: space.sm),
              Text(AppTexts.startupPlaceholder, style: text.body),
              SizedBox(height: space.sectionGap),
              // Sementara sampai Beranda dibangun (TASK-P034).
              FilledButton(
                onPressed: () => context.push(AppRoutes.tasks),
                child: const Text(AppTexts.openTasks),
              ),
              if (isDev) ...<Widget>[
                SizedBox(height: space.sm),
                Text(AppTexts.devBadge, style: text.caption),
                SizedBox(height: space.md),
                const DevCategorySeedButton(),
                SizedBox(height: space.sectionGap),
                const DesignPreviewSection(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
