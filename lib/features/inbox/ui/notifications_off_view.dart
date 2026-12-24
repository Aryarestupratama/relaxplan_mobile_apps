import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Isi layar Notifikasi saat notifikasi aplikasi mati di sistem (mockup 46):
/// ajakan ("Buka pengaturan HP", "Nanti saja") dan tiga baris saklar
/// yang nonaktif. Saklar hanya penanda; belum menyimpan apa pun.
class NotificationsOffView extends StatelessWidget {
  const NotificationsOffView({
    super.key,
    required this.onOpenSettings,
    required this.onLater,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.md,
        space.screenPadding,
        space.screenPadding,
      ),
      children: <Widget>[
        // Tanpa kartu: ajakan langsung di latar layar (mockup 46).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            width: RbSize.touchTarget,
            height: RbSize.touchTarget,
            decoration: BoxDecoration(
              color: colors.soft,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(
                RbIcons.bellOff,
                size: RbSize.icon,
                color: colors.primary,
              ),
            ),
          ),
        ),
        SizedBox(height: space.md),
        Semantics(
          header: true,
          child: Text(
            AppTexts.notifOffTitle,
            style: text.body.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        SizedBox(height: space.xs),
        Text(
          AppTexts.notifOffMessage,
          style: text.small.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: space.md),
        FilledButton(
          key: const Key('notif_off_open_settings'),
          onPressed: onOpenSettings,
          child: const Text(AppTexts.notifOffOpenSettings),
        ),
        SizedBox(height: space.xs),
        TextButton(
          key: const Key('notif_off_later'),
          onPressed: onLater,
          child: const Text(
            AppTexts.notifOffLater,
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        SizedBox(height: space.sectionGap),
        const _OffSwitchRow(label: AppTexts.notifOffTaskReminder),
        Divider(height: RbSize.borderWidth, color: colors.hairline),
        const _OffSwitchRow(label: AppTexts.notifOffFocusBreak),
        Divider(height: RbSize.borderWidth, color: colors.hairline),
        const _OffSwitchRow(label: AppTexts.notifOffSleepReminder),
        SizedBox(height: space.md),
        Text(
          AppTexts.notifOffHint,
          style: text.caption.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _OffSwitchRow extends StatelessWidget {
  const _OffSwitchRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.rbSpace.xs),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: text.body)),
          // `onChanged: null` membuat saklar nonaktif dan terbaca "nonaktif"
          // oleh pembaca layar.
          Semantics(
            label: label,
            child: const Switch(value: false, onChanged: null),
          ),
        ],
      ),
    );
  }
}
