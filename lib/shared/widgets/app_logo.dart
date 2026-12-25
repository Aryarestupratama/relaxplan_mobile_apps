import 'package:flutter/material.dart';

/// Logo Relaxplan (`assets/brand/logo.png`, kotak bulat biru tua dengan lingkaran
/// dan centang). Gambar tetap, tidak mengikuti tema (identitas merek, sama
/// dengan ikon aplikasi). Dekoratif bila [label] kosong.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.label});

  static const String asset = 'assets/brand/logo.png';

  final double size;

  /// Label pembaca layar; bila `null`, logo tidak dibacakan (nama aplikasi
  /// sudah tampil sebagai teks di sebelahnya).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final String? text = label;
    return Image.asset(
      asset,
      key: const Key('app_logo'),
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: text == null,
      semanticLabel: text,
    );
  }
}
