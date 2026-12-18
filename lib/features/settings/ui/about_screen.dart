import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tentang Relaxplan (mockup): logo, nama, versi, empat baris tautan.
/// "Beri nilai" belum berfungsi (OQ-P109); lisensi memakai halaman lisensi
/// bawaan Flutter.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final String? version = ref.watch(appVersionProvider).value;

    Widget row(Key key, String title, VoidCallback onTap, {bool last = false}) {
      return Column(
        children: <Widget>[
          InkWell(
            key: key,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: space.md,
                  vertical: space.sm,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(title, style: text.h3)),
                    const Icon(RbIcons.chevronRight, size: RbSize.iconSmall),
                  ],
                ),
              ),
            ),
          ),
          if (!last) Divider(height: 1, color: colors.border),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Center(
              child: ExcludeSemantics(
                child: Container(
                  padding: EdgeInsets.all(space.lg),
                  decoration: BoxDecoration(
                    color: colors.softLavender,
                    borderRadius: BorderRadius.circular(space.lg),
                  ),
                  child: Icon(
                    RbIcons.calendar,
                    size: RbSize.iconSmall * 2,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
            SizedBox(height: space.md),
            Semantics(
              header: true,
              child: Text(
                AppTexts.appName,
                style: text.h1,
                textAlign: TextAlign.center,
              ),
            ),
            Text(
              AppTexts.shareTagline,
              style: text.small,
              textAlign: TextAlign.center,
            ),
            if (version != null)
              Text(
                AppTexts.settingsAboutVersion(version),
                key: const Key('about_version'),
                style: text.small,
                textAlign: TextAlign.center,
              ),
            SizedBox(height: space.lg),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  row(
                    const Key('about_terms'),
                    AppTexts.aboutTerms,
                    () => context.push(AppRoutes.terms),
                  ),
                  row(
                    const Key('about_privacy'),
                    AppTexts.aboutPrivacy,
                    () => context.push(AppRoutes.privacy),
                  ),
                  row(
                    const Key('about_licenses'),
                    AppTexts.aboutLicenses,
                    () => showLicensePage(
                      context: context,
                      applicationName: AppTexts.appName,
                      applicationVersion: version,
                    ),
                  ),
                  row(
                    const Key('about_rate'),
                    AppTexts.aboutRate,
                    () => Snack.show(context, AppTexts.settingsSoon),
                    last: true,
                  ),
                ],
              ),
            ),
            SizedBox(height: space.lg),
            Text(
              AppTexts.aboutEcosystem,
              style: text.small,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: space.lg),
            SurfaceCard(
              color: colors.softLavender,
              child: Text(AppTexts.aboutNote, style: text.small),
            ),
          ],
        ),
      ),
    );
  }
}
