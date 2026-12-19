import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Ilustrasi SVG yang warnanya mengikuti tema aktif (TASK-P151). Di berkas
/// SVG, `#0A2244` diganti ke `ink` dan `#DED4FF` ke `soft` milik tema.
/// Hasil penggantian disimpan per aset dan per pasangan warna, jadi
/// berganti tema hanya memakai ulang teks yang sudah dihitung.
///
/// Dekoratif: tidak dibaca pembaca layar.
class ThemedSvg extends StatefulWidget {
  const ThemedSvg({
    super.key,
    required this.asset,
    required this.width,
    required this.height,
  });

  /// Jalur aset, mis. `assets/illustrations/meja_belajar.svg`.
  final String asset;
  final double width;
  final double height;

  /// Warna asli di berkas SVG yang diganti.
  static const String sourceInk = '#0A2244';
  static const String sourceSoft = '#DED4FF';

  static final Map<String, String> _themed = <String, String>{};

  /// Banyak hasil penggantian yang tersimpan (untuk uji).
  static int get cachedCount => _themed.length;

  static void clearCache() => _themed.clear();

  static String hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// Mengganti dua warna sumber sekaligus dalam satu lintasan, supaya
  /// hasil penggantian pertama tidak ikut diganti lagi.
  static String themed(
    String asset,
    String raw, {
    required Color ink,
    required Color soft,
  }) {
    final String inkHex = hex(ink);
    final String softHex = hex(soft);
    return _themed.putIfAbsent(
      '$asset|$inkHex|$softHex',
      () => raw.replaceAllMapped(
        RegExp('$sourceInk|$sourceSoft', caseSensitive: false),
        (Match m) => m[0]!.toUpperCase() == sourceInk ? inkHex : softHex,
      ),
    );
  }

  @override
  State<ThemedSvg> createState() => _ThemedSvgState();
}

class _ThemedSvgState extends State<ThemedSvg> {
  late Future<String> _raw = rootBundle.loadString(widget.asset);

  @override
  void didUpdateWidget(ThemedSvg oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset != widget.asset) {
      _raw = rootBundle.loadString(widget.asset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: FutureBuilder<String>(
          future: _raw,
          builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
            final String? raw = snapshot.data;
            if (raw == null) {
              return const SizedBox.shrink();
            }
            return SvgPicture.string(
              ThemedSvg.themed(
                widget.asset,
                raw,
                ink: colors.ink,
                soft: colors.soft,
              ),
              width: widget.width,
              height: widget.height,
              fit: BoxFit.contain,
            );
          },
        ),
      ),
    );
  }
}
