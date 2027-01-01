import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Isi layar Notifikasi saat notifikasi aplikasi mati di sistem (mockup 46):
/// kartu ajakan persik ("Buka pengaturan HP", "Nanti saja") dan kartu
/// putih berisi tiga baris saklar nonaktif. Saklar hanya penanda; belum menyimpan apa pun.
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
        space.lg,
        space.screenPadding,
        space.screenPadding,
      ),
      children: <Widget>[
        Container(
          key: const Key('notif_off_card'),
          padding: EdgeInsets.all(space.lg),
          decoration: BoxDecoration(
            color: colors.softPeach,
            borderRadius: RbRadius.panel,
            boxShadow: RbShadow.card(colors),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: RbSize.categoryIconCircle,
                  height: RbSize.categoryIconCircle,
                  decoration: BoxDecoration(
                    color: colors.card,
                    shape: BoxShape.circle,
                  ),
                  child: ExcludeSemantics(
                    child: Icon(
                      RbIcons.bellOff,
                      size: RbSize.iconSmall,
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
              SizedBox(height: space.lg),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: RbRadius.pill,
                  boxShadow: RbShadow.panel(colors),
                ),
                child: TapShrink(
                  child: FilledButton(
                    key: const Key('notif_off_open_settings'),
                    onPressed: onOpenSettings,
                    child: const Text(AppTexts.notifOffOpenSettings),
                  ),
                ),
              ),
              SizedBox(height: space.sm),
              TextButton(
                key: const Key('notif_off_later'),
                onPressed: onLater,
                child: const Text(
                  AppTexts.notifOffLater,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: space.md),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: space.md,
            vertical: space.xs,
          ),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: RbRadius.bubble,
            boxShadow: RbShadow.card(colors),
          ),
          child: Column(
            children: <Widget>[
              const _OffSwitchRow(label: AppTexts.notifOffTaskReminder),
              Divider(height: RbSize.borderWidth, color: colors.hairline),
              const _OffSwitchRow(label: AppTexts.notifOffFocusBreak),
              Divider(height: RbSize.borderWidth, color: colors.hairline),
              const _OffSwitchRow(label: AppTexts.notifOffSleepReminder),
            ],
          ),
        ),
        SizedBox(height: space.md),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: space.xs),
          child: Text(
            AppTexts.notifOffHint,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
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
    final colors = context.rbColors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.rbSpace.xs),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: context.rbText.small)),
          // `onChanged: null` membuat saklar nonaktif dan terbaca "nonaktif"
          // oleh pembaca layar.
          Semantics(
            label: label,
            child: Switch(
              value: false,
              onChanged: null,
              trackColor: WidgetStatePropertyAll<Color>(colors.surfaceAlt),
              trackOutlineColor: WidgetStatePropertyAll<Color>(colors.border),
              thumbColor: WidgetStatePropertyAll<Color>(colors.inputBorder),
              // Ikon kosong membesarkan jempol saklar mati (mockup 46).
              thumbIcon: const WidgetStatePropertyAll<Icon>(Icon(null)),
            ),
          ),
        ],
      ),
    );
  }
}
