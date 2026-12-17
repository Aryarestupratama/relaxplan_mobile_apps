import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Baris "Bagi dengan AI" saat offline di Beranda (mockup 45): kartu putih
/// berisi ikon kilau di kotak lavender, judul, dan keterangan bahwa fitur ini
/// butuh internet. Tidak dapat diketuk; tampil hanya selama offline.
class AiOfflineCard extends StatelessWidget {
  const AiOfflineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      container: true,
      child: SurfaceCard(
        key: const Key('ai_offline_card'),
        child: Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Container(
                width: RbSize.settingsIconBox,
                height: RbSize.settingsIconBox,
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  borderRadius: RbRadius.input,
                ),
                child: Icon(
                  RbIcons.ai,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(AppTexts.splitTitle, style: text.h3),
                  SizedBox(height: space.xs),
                  Text(AppTexts.splitNeedsInternet, style: text.small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
