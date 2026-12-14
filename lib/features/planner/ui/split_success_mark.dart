import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Penanda sukses di layar Bagi dengan AI langkah 3 (mockup 12): kotak
/// bersudut membulat berisi centang, dengan dua titik hias di sudutnya.
///
/// Murni hiasan: arti "berhasil" sudah ada di judul layar, jadi seluruhnya
/// disembunyikan dari pembaca layar. Warna kotak `softMint` dan titik
/// `softLavender` serta `softSky` (saat ini alias lavender, OQ-DP1).
class SplitSuccessMark extends StatelessWidget {
  const SplitSuccessMark({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    Widget dot(Color color) => Container(
      width: RbSize.splitSuccessDot,
      height: RbSize.splitSuccessDot,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    return ExcludeSemantics(
      child: SizedBox(
        key: const Key('split_success_mark'),
        width: RbSize.splitSuccessArea,
        height: RbSize.splitSuccessArea,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: RbSize.splitSuccessTile,
              height: RbSize.splitSuccessTile,
              decoration: BoxDecoration(
                color: colors.softMint,
                borderRadius: RbRadius.panel,
              ),
              child: Icon(
                RbIcons.check,
                size: RbSize.icon,
                color: colors.primary,
              ),
            ),
            PositionedDirectional(
              top: RbSize.splitSuccessDot,
              start: RbSize.splitSuccessDot,
              child: dot(colors.softLavender),
            ),
            PositionedDirectional(
              top: RbSize.splitSuccessDot * 2,
              end: RbSize.splitSuccessDot,
              child: dot(colors.softSky),
            ),
          ],
        ),
      ),
    );
  }
}
