import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Baris acara pada Jadwal minggu (mockup 18): ikon kalender dalam lingkaran,
/// judul, dan jam atau "Seharian".
class ScheduleEventRow extends StatelessWidget {
  const ScheduleEventRow({
    super.key,
    required this.event,
    required this.onTap,
    this.divider = true,
  });

  final bool divider;

  final EventReminder event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String? time = event.startsAt;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.xs,
                vertical: space.sm,
              ),
              child: Container(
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
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: space.md),
                decoration: BoxDecoration(
                  border: divider
                      ? Border(bottom: BorderSide(color: colors.hairline))
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      event.title,
                      style: context.rbText.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: space.xs),
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            time == null
                                ? AppTexts.eventAllDay
                                : TaskLabels.time(time),
                            style: context.rbText.caption,
                          ),
                        ),
                        if (event.repeatRule != null) ...<Widget>[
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
    );
  }
}
