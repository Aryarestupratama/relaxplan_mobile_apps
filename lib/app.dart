import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/router/router_provider.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/crisis/state/crisis_providers.dart';
import 'package:relaxplan/features/reminders/ui/reminder_lifecycle_gate.dart';
import 'package:relaxplan/features/settings/state/theme_providers.dart';
import 'package:relaxplan/features/startup/ui/app_update_gate.dart';
import 'package:relaxplan/features/sync/ui/sync_lifecycle_gate.dart';
import 'package:relaxplan/shared/widgets/reduced_motion_scope.dart';

/// Akar aplikasi.
class RelaxplanApp extends ConsumerWidget {
  const RelaxplanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(crisisContactsPrefetchProvider);
    return MaterialApp.router(
      title: AppTexts.appName,
      debugShowCheckedModeBanner: false,
      theme: RbTheme.light(id: ref.watch(activeThemeProvider)),
      routerConfig: ref.watch(routerProvider),
      builder: (BuildContext context, Widget? child) => ReducedMotionScope(
        child: SyncLifecycleGate(
          child: ReminderLifecycleGate(
            child: AppUpdateGate(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
