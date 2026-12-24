import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Keterangan offline di bawah daftar Beranda (mockup 45): ikon kilau dan
/// satu kalimat. Tidak dapat diketuk; tampil hanya selama offline.
class AiOfflineCard extends StatelessWidget {
  const AiOfflineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      container: true,
      child: Padding(
        key: const Key('ai_offline_card'),
        padding: EdgeInsets.symmetric(vertical: space.md),
        child: Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                RbIcons.ai,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ),
            SizedBox(width: space.sm),
            Expanded(
              child: Text(
                AppTexts.splitNeedsInternet,
                style: context.rbText.small,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
