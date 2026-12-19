import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Peringatan estimasi (FR-P012a bagian 2): total rencana lebih kecil dari
/// estimasi tugas. Hanya peringatan, tidak menolak. Dipakai di formulir
/// ("Pakai ...") dan pratinjau ("Tambah waktu"); [onAction] null berarti
/// tanpa tombol. Ikon dan teks, bukan warna saja (RULE-P052).
class SplitShortfallCard extends StatelessWidget {
  const SplitShortfallCard({
    required this.planMinutes,
    required this.estimateMinutes,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    super.key,
  });

  final int planMinutes;
  final int estimateMinutes;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? label = actionLabel;
    final VoidCallback? action = onAction;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.all(space.md),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: RbRadius.input,
          border: Border.all(color: colors.warning.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                RbIcons.clock,
                size: RbSize.iconSmall,
                color: colors.warning,
              ),
            ),
            SizedBox(width: space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppTexts.splitShortfallTitle(planMinutes, estimateMinutes),
                    style: text.small.copyWith(color: colors.warning),
                  ),
                  SizedBox(height: space.xs),
                  Text(AppTexts.splitShortfallHint, style: text.small),
                  if (label != null && action != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        key: actionKey,
                        style: TextButton.styleFrom(
                          foregroundColor: colors.primary,
                          textStyle: text.button,
                          minimumSize: const Size(0, RbSize.touchTarget),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: action,
                        child: Text(label),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
