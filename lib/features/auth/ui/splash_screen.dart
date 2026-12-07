import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Layar tunggu singkat selama token dan ringkasan akun dibaca dari
/// penyimpanan aman. Tidak memakai jaringan.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Scaffold(
      body: Center(
        child: Text(
          AppTexts.appName,
          style: context.rbText.h1.copyWith(color: colors.primary),
        ),
      ),
    );
  }
}
