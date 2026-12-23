import 'package:flutter/material.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Satu baris Kotak Notifikasi (CMP-P23, mockup 31): kotak ikon pastel,
/// judul, isi, lalu jam di kanan atas dengan titik belum dibaca di bawahnya.
/// Tunda dan Hapus muncul saat baris digeser ([NotificationSwipe]) dan
/// tersedia sebagai aksi TalkBack (RULE-P055). Belum dibaca dan ditunda
/// ditandai dengan bentuk atau teks, bukan warna saja (RULE-P052).
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.item,
    required this.now,
    required this.onOpen,
  });

  final InboxItem item;
  final DateTime now;
  final VoidCallback onOpen;

  /// Warna kotak ikon per saluran (token tema; pastel masih satu warna
  /// sampai palet diperbarui, OQ-DP1).
  static Color tint(RbColors colors, String kind) {
    switch (ReminderChannel.fromId(kind)) {
      case ReminderChannel.deadline:
        return colors.softPeach;
      case ReminderChannel.focus:
        return colors.softMint;
      case ReminderChannel.sleep:
      case ReminderChannel.sleepAffirmation:
        return colors.softSky;
      case ReminderChannel.event:
      case null:
        return colors.softLavender;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool unread = item.isUnread(now);
    final DateTime? until = item.snoozedUntil;
    final bool snoozed = until != null && item.isSnoozed(now);
    // Teks sangat besar: jam turun ke bawah isi agar judul tetap lega.
    final bool large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final Widget time = Text(
      InboxLabels.clock(item.effectiveAt(now)),
      style: text.caption,
    );
    final Widget? dot = unread
        ? Semantics(
            label: AppTexts.inboxUnread,
            child: Container(
              width: RbSize.pageDot,
              height: RbSize.pageDot,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
          )
        : null;

    return SurfaceCard(
      onTap: onOpen,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= RbSize.inboxRowTrailingMin;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: RbSize.settingsIconBox,
                  height: RbSize.settingsIconBox,
                  decoration: BoxDecoration(
                    color: tint(colors, item.kind),
                    borderRadius: RbRadius.card,
                  ),
                  child: Icon(
                    InboxLabels.icon(item.kind),
                    size: RbSize.iconSmall,
                    color:
                        ReminderChannel.fromId(item.kind) ==
                            ReminderChannel.deadline
                        ? colors.warning
                        : colors.primary,
                  ),
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.h3,
                    ),
                    Text(
                      item.body,
                      maxLines: large ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.small,
                    ),
                    if (large) ...<Widget>[SizedBox(height: space.xs), time],
                    if (until != null && snoozed)
                      Padding(
                        padding: EdgeInsets.only(top: space.xs),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              RbIcons.alarm,
                              size: RbSize.iconSmall,
                              color: colors.primary,
                            ),
                            SizedBox(width: space.sm),
                            Expanded(
                              child: Text(
                                InboxLabels.snoozedUntil(until, now),
                                style: text.small,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (wide && (!large || dot != null)) ...<Widget>[
                SizedBox(width: space.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    if (!large) time,
                    if (dot != null) ...<Widget>[
                      SizedBox(height: space.xs),
                      dot,
                    ],
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
