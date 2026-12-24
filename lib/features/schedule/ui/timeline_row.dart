import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris timeline hari (mockup 13): jam di kolom
/// kiri, dan isi di kanan.
class TimelineRow extends StatelessWidget {
  const TimelineRow({super.key, required this.time, required this.child});

  /// Jam tampil, mis. "08.00". Hanya penanda visual; rentang lengkap ada di
  /// isi baris.
  final String time;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ExcludeSemantics(
          child: SizedBox(
            width: RbSize.timelineTimeColumn,
            child: Padding(
              // Sejajar dengan baris judul di kanan.
              padding: EdgeInsets.only(top: space.md, right: space.sm),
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
    );
  }
}
