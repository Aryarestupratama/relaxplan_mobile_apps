import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris timeline hari (mockup 13): garis pemisah tipis, jam di kolom
/// kiri, dan isi di kanan.
class TimelineRow extends StatelessWidget {
  const TimelineRow({super.key, required this.time, required this.child});

  /// Jam tampil, mis. "08.00". Hanya penanda visual; rentang lengkap ada di
  /// isi baris.
  final String time;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Divider(height: RbSize.borderWidth, color: colors.hairline),
        Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: SizedBox(
                  width: RbSize.timelineTimeColumn,
                  child: Padding(
                    padding: EdgeInsets.only(right: space.sm),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(time, style: context.rbText.caption),
                    ),
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ],
    );
  }
}
