import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris pada "Acara saya": ikon kalender dalam lingkaran, judul, dan
/// waktu; ikon ulang bila berulang.
class EventListRow extends StatelessWidget {
  const EventListRow({
    super.key,
    required this.title,
    required this.when,
    required this.repeats,
    required this.onTap,
    this.muted = false,
  });

  final String title;

  /// Mis. "Hari ini · 15.00".
  final String when;
  final bool repeats;
  final VoidCallback onTap;

  /// Acara yang sudah lewat: judul berwarna sekunder.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: <Widget>[
              Container(
                width: RbSize.circleButton,
                height: RbSize.circleButton,
                decoration: BoxDecoration(
                  color: colors.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  RbIcons.calendar,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.sm),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: space.md),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: colors.hairline)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: context.rbText.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: muted ? colors.textSecondary : null,
                        ),
                      ),
                      SizedBox(height: space.xs),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(when, style: context.rbText.caption),
                          ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
