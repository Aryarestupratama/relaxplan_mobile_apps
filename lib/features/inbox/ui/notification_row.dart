import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Satu baris Kotak Notifikasi (CMP-P23): kotak ikon pastel, judul, satu
/// baris isi, waktu di kanan, dan titik belum dibaca `primary`. Aksi Tunda
/// dan Hapus berupa tombol (bukan geser) supaya terjangkau TalkBack
/// (RULE-P055). Belum dibaca dan ditunda ditandai dengan teks atau ikon,
/// bukan warna saja (RULE-P052).
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.item,
    required this.now,
    required this.onOpen,
    required this.onSnooze,
    required this.onDelete,
  });

  final InboxItem item;
  final DateTime now;
  final VoidCallback onOpen;
  final VoidCallback onSnooze;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool unread = item.isUnread(now);
    final DateTime? until = item.snoozedUntil;
    final bool snoozed = until != null && item.isSnoozed(now);

    return SurfaceCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: RbSize.settingsIconBox,
                  height: RbSize.settingsIconBox,
                  decoration: BoxDecoration(
                    color: colors.softLavender,
                    borderRadius: RbRadius.card,
                  ),
                  child: Icon(
                    InboxLabels.icon(item.kind),
                    size: RbSize.iconSmall,
                    color: colors.primary,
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
                      style: unread
                          ? text.h3
                          : text.h3.copyWith(color: colors.textSecondary),
                    ),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.small,
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    InboxLabels.timeLabel(item.effectiveAt(now), now),
                    style: text.caption,
                  ),
                  if (unread)
                    Padding(
                      padding: EdgeInsets.only(top: space.xs),
                      child: Semantics(
                        label: AppTexts.inboxUnread,
                        child: Container(
                          width: RbSize.pageDot,
                          height: RbSize.pageDot,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (until != null && snoozed)
            Padding(
              padding: EdgeInsets.only(top: space.sm),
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
          Wrap(
            alignment: WrapAlignment.end,
            children: <Widget>[
              TextButton.icon(
                onPressed: onSnooze,
                icon: const Icon(RbIcons.alarm),
                label: Semantics(
                  label: AppTexts.inboxSnoozeItem(item.title),
                  excludeSemantics: true,
                  child: const Text(AppTexts.inboxSnooze),
                ),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(RbIcons.delete),
                label: Semantics(
                  label: AppTexts.inboxDeleteItem(item.title),
                  excludeSemantics: true,
                  child: const Text(AppTexts.delete),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
