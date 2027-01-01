import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Satu baris pada "Acara saya": kotak tanggal, judul, dan waktu; ikon ulang
/// bila berulang.
class EventListRow extends StatelessWidget {
  const EventListRow({
    super.key,
    required this.date,
    required this.title,
    required this.when,
    required this.repeats,
    required this.onTap,
    this.muted = false,
  });

  /// Tanggal yang ditampilkan (yyyy-MM-dd).
  final String date;
  final String title;

  /// Mis. "Hari ini, 15.00".
  final String when;
  final bool repeats;
  final VoidCallback onTap;

  /// Acara yang sudah lewat: warna diredam.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    // "15 Des" menjadi angka dan bulan.
    final List<String> parts = TaskLabels.dayMonth(date).split(' ');
    final Color dateColor = muted ? colors.textSecondary : colors.text;

    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.lg,
              vertical: space.md,
            ),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: RbSize.touchTarget,
                      minHeight: RbSize.touchTarget,
                    ),
                    padding: EdgeInsets.all(space.xs),
                    decoration: BoxDecoration(
                      color: muted ? colors.surfaceAlt : colors.soft,
                      borderRadius: RbRadius.card,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          parts.first,
                          style: text.body.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: dateColor,
                          ),
                        ),
                        Text(
                          parts.last,
                          style: text.caption.copyWith(
                            height: 1.2,
                            color: dateColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: text.body.copyWith(
                          fontWeight: muted ? FontWeight.w500 : FontWeight.w600,
                          color: muted ? colors.textSecondary : null,
                        ),
                      ),
                      Row(
                        children: <Widget>[
                          Flexible(child: Text(when, style: text.caption)),
                          if (repeats) ...<Widget>[
                            SizedBox(width: space.xs),
                            Icon(
                              RbIcons.repeat,
                              size: RbSize.iconTiny,
                              color: colors.textSecondary,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
