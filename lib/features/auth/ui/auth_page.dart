import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Kerangka layar akun (tamu): nama aplikasi, judul, keterangan singkat,
/// lalu isi yang dapat digulir. Tombol kembali muncul bila layar dibuka di
/// atas layar lain.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? subtitleText = subtitle;

    return Scaffold(
      appBar: Navigator.of(context).canPop() ? AppBar() : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(space.guestPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                AppTexts.appName,
                style: text.h3.copyWith(color: colors.primary),
              ),
              SizedBox(height: space.lg),
              Semantics(header: true, child: Text(title, style: text.h1)),
              if (subtitleText != null) ...<Widget>[
                SizedBox(height: space.sm),
                Text(subtitleText, style: text.small),
              ],
              SizedBox(height: space.xl),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
