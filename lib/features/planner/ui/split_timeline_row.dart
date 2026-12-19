import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris garis waktu pratinjau (mockup 15): rel di kiri dengan titik
/// (atau ikon) dan garis penghubung, lalu [child] (baris hari atau hari
/// istirahat).
///
/// Rel dan titik bersifat dekoratif; urutan hari sudah jelas dari teks.
class SplitTimelineRow extends StatelessWidget {
  const SplitTimelineRow({
    required this.child,
    required this.isFirst,
    required this.isLast,
    this.muted = false,
    this.alert = false,
    this.icon,
    super.key,
  });

  final Widget child;
  final bool isFirst;
  final bool isLast;

  /// Titik lebih lembut untuk hari istirahat.
  final bool muted;

  /// Titik merah untuk hari bentrok atau hari tenggat. Makna tetap ada di
  /// teks baris (RULE-P052).
  final bool alert;

  /// Ikon pengganti titik (hari istirahat: bulan).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Color line = colors.border;
    // Titik sejajar dengan baris pertama kartu.
    final double dotTop = space.xs;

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
                  if (icon != null)
                    Positioned(
                      top:
                          dotTop -
                          (RbSize.splitRailIcon - RbSize.splitRailDot) / 2,
                      child: Container(
                        color: colors.pageBg,
                        child: Icon(
                          icon,
                          size: RbSize.splitRailIcon,
                          color: colors.textMuted,
                        ),
                      ),
                    )
                  else
                    Positioned(
                      top: dotTop,
                      child: Container(
                        width: RbSize.splitRailDot,
                        height: RbSize.splitRailDot,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: alert
                              ? colors.previewAlert
                              : muted
                              ? colors.textMuted
                              : colors.primary,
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
