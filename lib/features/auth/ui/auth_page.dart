import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Kerangka layar akun (tamu): judul, keterangan singkat, lalu isi yang
/// dapat digulir. Nama aplikasi di atas judul tampil kecuali [showBrand]
/// dimatikan (Masuk dan Daftar, mockup 5 dan 6). [footer] menempel di dasar
/// layar bila isi pendek, dan ikut tergulir bila layar penuh. Tombol kembali
/// muncul bila layar dibuka di atas layar lain.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.footer,
    this.showBrand = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? footer;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? subtitleText = subtitle;
    final Widget? footerWidget = footer;

    return Scaffold(
      appBar: Navigator.of(context).canPop() ? AppBar() : null,
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.all(space.guestPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (showBrand) ...<Widget>[
                      Text(
                        AppTexts.appName,
                        style: text.h3.copyWith(color: colors.primary),
                      ),
                      SizedBox(height: space.lg),
                    ],
                    Semantics(header: true, child: Text(title, style: text.h1)),
                    if (subtitleText != null) ...<Widget>[
                      SizedBox(height: space.sm),
                      Text(subtitleText, style: text.small),
                    ],
                    SizedBox(height: space.xl),
                    ...children,
                    if (footerWidget != null)
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(top: space.lg),
                            child: footerWidget,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
