import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris garis waktu pratinjau (mockup 11): rel di kiri dengan titik
/// dan garis penghubung, lalu [child] (kartu hari atau hari istirahat).
///
/// Rel dan titik bersifat dekoratif; urutan hari sudah jelas dari teks.
class SplitTimelineRow extends StatelessWidget {
  const SplitTimelineRow({
    required this.child,
    required this.isFirst,
    required this.isLast,
    this.muted = false,
    super.key,
  });

  final Widget child;
  final bool isFirst;
  final bool isLast;

  /// Titik lebih lembut untuk hari istirahat.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Color line = colors.border;
    // Titik sejajar dengan baris pertama kartu.
    final double dotTop = space.md;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExcludeSemantics(
            child: SizedBox(
              width: RbSize.splitRailWidth,
              child: Stack(
                alignment: AlignmentDirectional.topCenter,
                children: <Widget>[
                  if (!(isFirst && isLast))
                    Positioned(
                      top: isFirst ? dotTop : 0,
                      bottom: isLast ? null : 0,
                      height: isLast ? dotTop : null,
                      child: Container(
                        width: RbSize.borderWidthSelected,
                        color: line,
                      ),
                    ),
                  Positioned(
                    top: dotTop,
                    child: Container(
                      width: RbSize.splitRailDot,
                      height: RbSize.splitRailDot,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: muted ? colors.textMuted : colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: space.cardGap),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
