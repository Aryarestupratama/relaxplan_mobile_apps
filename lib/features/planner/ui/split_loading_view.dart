import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Menunggu usulan pembagian (SCR-P14, mockup 10): panel ilustrasi pastel
/// dengan ikon AI, judul dan keterangan, tiga baris kerangka sebentuk
/// pratinjau, dan tombol "Batal" yang menempel di bawah layar.
///
/// Panel dan kerangka bersifat dekoratif dan statis; keterangan
/// placeholder "[Animasi: ...]" di mockup tidak ditampilkan (OQ-P54).
class SplitLoadingView extends StatelessWidget {
  const SplitLoadingView({required this.onCancel, super.key});

  /// "Batal": kembali ke formulir dengan isian utuh.
  final VoidCallback onCancel;

  static const int skeletonRows = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.lg,
              space.screenPadding,
              space.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    height: RbSize.splitLoadingPanelHeight,
                    decoration: BoxDecoration(
                      color: colors.softLavender,
                      borderRadius: RbRadius.panel,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: RbSize.splitLoadingIconCircle,
                      height: RbSize.splitLoadingIconCircle,
                      decoration: BoxDecoration(
                        color: colors.card,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        RbIcons.ai,
                        size: RbSize.icon,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: space.xl),
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: Column(
                    children: <Widget>[
                      Text(
                        AppTexts.splitLoadingTitle,
                        style: text.h3,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: space.xs),
                      Text(
                        AppTexts.splitLoadingMessage,
                        style: text.small,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: space.xl),
                ExcludeSemantics(
                  child: Column(
                    children: <Widget>[
                      for (int i = 1; i <= skeletonRows; i++) ...<Widget>[
                        if (i > 1) SizedBox(height: space.sm),
                        _SkeletonRow(key: Key('split_skeleton_$i')),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.xs,
            space.screenPadding,
            space.md,
          ),
          child: TextButton(
            key: const Key('split_loading_cancel'),
            style: TextButton.styleFrom(
              minimumSize: const Size(RbSize.touchTarget, RbSize.touchTarget),
              foregroundColor: colors.textSecondary,
            ),
            onPressed: onCancel,
            child: const Text(AppTexts.cancel),
          ),
        ),
      ],
    );
  }
}

/// Satu baris kerangka: kartu pastel dengan dua batang teks di kiri dan
/// satu pil di kanan, seukuran baris hari di pratinjau.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    Widget bar(double widthFactor) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: RbSize.skeletonBarHeight,
        decoration: BoxDecoration(
          color: colors.border,
          borderRadius: RbRadius.pill,
        ),
      ),
    );

    return Container(
      height: RbSize.skeletonRowHeight,
      padding: EdgeInsets.symmetric(horizontal: space.md),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.card,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              // Lebar penuh agar batang rata kiri menurut `widthFactor`.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                bar(0.4),
                SizedBox(height: space.xs),
                bar(0.75),
              ],
            ),
          ),
          SizedBox(width: space.md),
          Container(
            width: RbSize.skeletonPillWidth,
            height: RbSize.skeletonPillHeight,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: RbRadius.pill,
            ),
          ),
        ],
      ),
    );
  }
}
