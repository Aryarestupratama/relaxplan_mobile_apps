import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Ajakan "Bagi dengan AI" di Beranda (CMP-P11, FR-P007): ikon kilau di
/// lingkaran putih, judul dan satu kalimat, dengan tombol di sisi kanan
/// (mockup B). Pada teks sistem besar tombol turun ke bawah teks agar tidak
/// memeras kalimatnya.
class AiHintCard extends StatelessWidget {
  const AiHintCard({required this.onAction, super.key});

  final VoidCallback onAction;

  /// Skala teks di atas ini memindahkan tombol ke bawah teks.
  static const double _stackedTextScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool stacked =
        MediaQuery.textScalerOf(context).scale(1) > _stackedTextScale;

    final Widget icon = ExcludeSemantics(
      child: Container(
        width: RbSize.categoryIconCircle,
        height: RbSize.categoryIconCircle,
        decoration: BoxDecoration(
          color: colors.card.withValues(alpha: 0.6),
          shape: BoxShape.circle,
        ),
        child: Icon(RbIcons.ai, size: RbSize.icon, color: colors.primary),
      ),
    );
    final Widget message = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppTexts.aiHintTitle, style: text.h3),
        SizedBox(height: space.xs),
        Text(AppTexts.aiHintMessage, style: text.small),
      ],
    );
    final Widget button = TapShrink(
      child: OutlinedButton(
        key: const Key('ai_hint_button'),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: space.md),
        ),
        onPressed: onAction,
        child: const Text(AppTexts.splitTitle),
      ),
    );

    return SurfaceCard(
      color: colors.tint,
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    icon,
                    SizedBox(width: space.md),
                    Expanded(child: message),
                  ],
                ),
                SizedBox(height: space.md),
                button,
              ],
            )
          : Row(
              children: <Widget>[
                icon,
                SizedBox(width: space.md),
                Expanded(child: message),
                SizedBox(width: space.sm),
                button,
              ],
            ),
    );
  }
}
