import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/step_progress_bar.dart';

/// Kepala layar Bagi dengan AI (mockup 13 dan 15): baris atas berisi tombol
/// kembali dan teks "Langkah n dari 3" di kanan, tiga segmen di bawahnya, lalu
/// judul besar dengan keterangan opsional. Judul dan teks boleh turun baris
/// pada teks besar, jadi tidak terpotong.
class SplitHeader extends StatelessWidget {
  const SplitHeader({
    super.key,
    required this.step,
    this.title,
    this.subtitle,
  });

  /// Langkah aktif: 1 isian, 2 pratinjau, 3 sukses.
  final int step;

  /// Judul kepala; bawaan "Bagi dengan AI". Pratinjau memakai "Pratinjau
  /// jadwal" (mockup 15).
  final String? title;

  /// Keterangan di bawah judul (hanya pada formulir isian).
  final String? subtitle;

  static const int stepCount = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? sub = subtitle;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.xs,
        space.xs,
        space.screenPadding,
        space.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                key: const Key('split_back'),
                tooltip: AppTexts.back,
                constraints: const BoxConstraints(
                  minWidth: RbSize.touchTarget,
                  minHeight: RbSize.touchTarget,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(RbIcons.back, color: colors.primary),
              ),
              const Spacer(),
              Flexible(
                flex: 2,
                child: Text(
                  AppTexts.pageIndicatorLabel(step, stepCount),
                  key: const Key('split_step_label'),
                  textAlign: TextAlign.end,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
              ),
            ],
          ),
          SizedBox(height: space.xs),
          Padding(
            padding: EdgeInsetsDirectional.only(start: space.md),
            child: StepProgressBar(step: step, count: stepCount),
          ),
          SizedBox(height: space.md),
          Padding(
            padding: EdgeInsetsDirectional.only(start: space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(title ?? AppTexts.splitTitle, style: text.h2),
                ),
                if (sub != null) ...<Widget>[
                  SizedBox(height: space.xs),
                  Text(
                    sub,
                    key: const Key('split_subtitle'),
                    style: text.small.copyWith(color: colors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
