import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/shared/widgets/app_logo.dart';

/// Layar tunggu singkat selama token dan ringkasan akun dibaca dari
/// penyimpanan aman. Tidak memakai jaringan.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const AppLogo(size: 88),
            SizedBox(height: context.rbSpace.md),
            Text(
              AppTexts.appName,
              style: context.rbText.h1.copyWith(color: colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
