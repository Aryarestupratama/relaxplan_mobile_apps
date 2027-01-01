import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu satu pengingat tidur (mockup 26): judul dengan saklar, lalu bila ada
/// pratinjau pesan notifikasi, keterangan waktu, dan catatan. Mengetuk baris
/// judul juga mengubah saklar. Hanya tampilan; perubahan lewat [onChanged].
class SleepReminderCard extends StatelessWidget {
  const SleepReminderCard({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.switchKey,
    this.description,
    this.preview,
    this.caption,
    this.note,
    this.plain = false,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key switchKey;

  /// Penjelasan singkat di bawah judul.
  final String? description;

  /// Isi pesan notifikasi yang akan muncul.
  final String? preview;

  /// Kapan pengingat muncul.
  final String? caption;
  final String? note;

  /// Baris tanpa kartu (mockup 38): judul dan keterangan di kiri, saklar di
  /// kanan. Keterangan menggabungkan [caption], [preview], dan [description].
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? descriptionText = description;
    final String? previewText = preview;
    final String? captionText = caption;
    final String? noteText = note;
    if (plain) {
      final String below = <String>[
        ?captionText,
        ?previewText,
        ?descriptionText,
      ].join('. ').replaceAll('..', '.');
      return MergeSemantics(
        child: InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.lg,
              vertical: space.md,
            ),
            child: Row(
              spacing: space.sm,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: text.small.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (below.isNotEmpty)
                        Text(
                          below,
                          style: text.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Switch(key: switchKey, value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      );
    }
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MergeSemantics(
            child: InkWell(
              onTap: () => onChanged(!value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                child: Row(
                  spacing: space.sm,
                  children: <Widget>[
                    Expanded(child: Text(title, style: text.h3)),
                    Switch(key: switchKey, value: value, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ),
          if (descriptionText != null) ...<Widget>[
            SizedBox(height: space.xs),
            Text(
              descriptionText,
              style: text.small.copyWith(color: colors.textSecondary),
            ),
          ],
          if (previewText != null) ...<Widget>[
            SizedBox(height: space.sm),
            Container(
              padding: EdgeInsets.all(space.md),
              decoration: BoxDecoration(
                color: colors.surfaceAlt,
                borderRadius: RbRadius.card,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: space.sm,
                children: <Widget>[
                  Icon(
                    RbIcons.bell,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                  Expanded(child: Text(previewText, style: text.small)),
                ],
              ),
            ),
          ],
          if (captionText != null) ...<Widget>[
            SizedBox(height: space.sm),
            Text(
              captionText,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
          if (noteText != null) ...<Widget>[
            SizedBox(height: space.sm),
            Text(
              noteText,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
