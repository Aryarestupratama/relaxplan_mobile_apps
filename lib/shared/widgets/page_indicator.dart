import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Penanda halaman (CMP-P17): titik aktif berupa pil memanjang `primary`,
/// titik lain lingkaran `border`. TalkBack membaca "Langkah n dari N";
/// titiknya sendiri disembunyikan dari pembaca layar.
class PageIndicator extends StatelessWidget {
  const PageIndicator({super.key, required this.count, required this.index});

  final int count;

  /// Halaman aktif, mulai dari 0.
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Duration duration = RbMotion.resolve(context, RbMotion.feedback);

    return Semantics(
      liveRegion: true,
      label: AppTexts.pageIndicatorLabel(index + 1, count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < count; i++)
            AnimatedContainer(
              key: Key('page_dot_$i'),
              duration: duration,
              curve: RbMotion.curve,
              margin: EdgeInsets.symmetric(horizontal: space.xs),
              width: i == index ? RbSize.pageDotActiveWidth : RbSize.pageDot,
              height: RbSize.pageDot,
              decoration: BoxDecoration(
                color: i == index ? colors.primary : colors.border,
                borderRadius: RbRadius.pill,
              ),
            ),
        ],
      ),
    );
  }
}
