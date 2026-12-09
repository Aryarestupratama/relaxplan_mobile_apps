import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ajakan lembut di Beranda saat notifikasi mati (FR-P011). Bukan galat dan
/// tidak berwarna merah (RULE-P052); dapat ditutup untuk sisa sesi.
class ReminderHintCard extends StatelessWidget {
  const ReminderHintCard({
    required this.onAction,
    required this.onClose,
    super.key,
  });

  final VoidCallback onAction;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SurfaceCard(
      key: const Key('reminder_hint_card'),
      color: colors.softPeach,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(RbIcons.bell, size: RbSize.icon, color: colors.primary),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(AppTexts.reminderHintTitle, style: text.h3),
                SizedBox(height: space.xs),
                Text(AppTexts.reminderHintMessage, style: text.body),
                TextButton(
                  key: const Key('reminder_hint_action'),
                  onPressed: onAction,
                  child: const Text(AppTexts.reminderHintAction),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('reminder_hint_close'),
            tooltip: AppTexts.close,
            onPressed: onClose,
            icon: const Icon(RbIcons.close),
          ),
        ],
      ),
    );
  }
}
