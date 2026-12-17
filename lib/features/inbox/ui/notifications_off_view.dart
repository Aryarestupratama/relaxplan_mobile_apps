import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Isi layar Notifikasi saat notifikasi aplikasi mati di sistem (mockup 46):
/// kartu ajakan ("Buka pengaturan HP", "Nanti saja") dan tiga baris saklar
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
        SurfaceCard(
          color: colors.softLavender,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: RbSize.touchTarget,
                  height: RbSize.touchTarget,
                  decoration: BoxDecoration(
                    color: colors.card,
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
                child: Text(AppTexts.notifOffTitle, style: text.h3),
              ),
              SizedBox(height: space.xs),
              Text(
                AppTexts.notifOffMessage,
                style: text.small.copyWith(color: colors.textSecondary),
              ),
              SizedBox(height: space.lg),
              FilledButton(
                key: const Key('notif_off_open_settings'),
                onPressed: onOpenSettings,
                child: const Text(AppTexts.notifOffOpenSettings),
              ),
              SizedBox(height: space.xs),
              TextButton(
                key: const Key('notif_off_later'),
                onPressed: onLater,
                child: const Text(AppTexts.notifOffLater),
              ),
            ],
          ),
        ),
        SizedBox(height: space.sectionGap),
        const _OffSwitchRow(label: AppTexts.notifOffTaskReminder),
        SizedBox(height: space.cardGap),
        const _OffSwitchRow(label: AppTexts.notifOffFocusBreak),
        SizedBox(height: space.cardGap),
        const _OffSwitchRow(label: AppTexts.notifOffSleepReminder),
        SizedBox(height: space.md),
        Text(
          AppTexts.notifOffHint,
          style: text.caption.copyWith(color: colors.primary),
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
    return SurfaceCard(
      padding: EdgeInsets.symmetric(
        horizontal: context.rbSpace.cardPadding,
        vertical: context.rbSpace.xs,
      ),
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
