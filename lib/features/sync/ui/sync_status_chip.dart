import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/sync/state/sync_display.dart';

/// Chip status sinkron (CMP-P15): ikon + teks, warna netral, tanpa merah
/// (RULE-P052). Perubahan diumumkan halus lewat `liveRegion`.
class SyncStatusChip extends StatelessWidget {
  const SyncStatusChip({super.key, required this.display});

  final SyncDisplay display;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final (IconData icon, String label) = switch (display) {
      SyncDisplay.saved => (RbIcons.syncSaved, AppTexts.syncChipSaved),
      SyncDisplay.pending => (RbIcons.syncPending, AppTexts.syncChipPending),
      SyncDisplay.offline => (RbIcons.offline, AppTexts.syncChipOffline),
    };

    return Semantics(
      liveRegion: true,
      label: AppTexts.syncChipSemantics(label),
      excludeSemantics: true,
      child: Container(
        key: const Key('sync_status_chip'),
        constraints: const BoxConstraints(minHeight: RbSize.chipHeight),
        padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.xs),
        decoration: BoxDecoration(
          color: colors.surfaceAlt,
          borderRadius: RbRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: RbSize.iconSmall, color: colors.textSecondary),
            SizedBox(width: space.xs),
            Flexible(
              child: Text(
                label,
                style: context.rbText.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
