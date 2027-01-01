import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';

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
    this.hero = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? footer;
  final bool showBrand;

  /// Kepala lavender bernama aplikasi dan lembar putih (Daftar, Masuk).
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? subtitleText = subtitle;
    final Widget? footerWidget = footer;

    final bool canPop = Navigator.of(context).canPop();
    final double top = MediaQuery.paddingOf(context).top;

    final Widget page = Scaffold(
      appBar: !hero && canPop ? AppBar() : null,
      body: SafeArea(
        top: !hero,
        child: CustomScrollView(
          slivers: <Widget>[
            if (hero)
              SliverToBoxAdapter(
                child: Container(
                  color: colors.softLavender,
                  height: top + 144,
                  padding: EdgeInsets.only(top: top),
                  child: Stack(
                    children: <Widget>[
                      Center(
                        child: Text(
                          AppTexts.appName,
                          style: text.h2.copyWith(color: colors.primary),
                        ),
                      ),
                      if (canPop)
                        const Align(
                          alignment: Alignment.topLeft,
                          child: BackButton(),
                        ),
                    ],
                  ),
                ),
              ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: _sheet(
                context,
                Padding(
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
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: hero
                              ? text.h2.copyWith(fontWeight: text.h1.fontWeight)
                              : text.h1,
                        ),
                      ),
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
            ),
          ],
        ),
      ),
    );
    return hero ? SoftFields(child: page) : page;
  }

  Widget _sheet(BuildContext context, Widget child) {
    if (!hero) {
      return child;
    }
    final colors = context.rbColors;
    // Lavender di belakang agar sudut lembar tampak membulat di atas kepala.
    return ColoredBox(
      color: colors.softLavender,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.pageBg,
          borderRadius: RbRadius.sheet,
        ),
        child: child,
      ),
    );
  }
}
