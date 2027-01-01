import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_logo.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

/// Tentang Relaxplan (mockup): logo, nama, versi, empat baris tautan.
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
                padding: EdgeInsets.symmetric(vertical: space.sm),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(title, style: text.h3)),
                    const Icon(RbIcons.chevronRight, size: RbSize.iconSmall),
                  ],
                ),
              ),
            ),
          ),
          if (!last) Divider(height: 1, color: colors.hairline),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(backgroundColor: colors.surfaceAlt),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Staggered(
              duration: RbMotion.appearLong,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Center(child: AppLogo(size: 88)),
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
                  style: text.small.copyWith(color: colors.textSecondary),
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
                  borderColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: space.md),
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
              ],
            ),
          ],
        ),
      ),
    );
  }
}
