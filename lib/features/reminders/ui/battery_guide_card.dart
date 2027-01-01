import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Panduan penghemat baterai (FR-P011). Teks saja ditambah dua tombol ke
/// layar pengaturan sistem publik; panduan per merek tidak membuka layar
/// OEM karena komponennya tidak terdokumentasi (Architecture 6.12).
class BatteryGuideCard extends StatefulWidget {
  const BatteryGuideCard({
    required this.onOpenBattery,
    required this.onOpenAppInfo,
    super.key,
  });

  final VoidCallback onOpenBattery;
  final VoidCallback onOpenAppInfo;

  @override
  State<BatteryGuideCard> createState() => _BatteryGuideCardState();
}

class _BatteryGuideCardState extends State<BatteryGuideCard> {
  bool _brandTipsOpen = false;

  Widget _bullet(BuildContext context, String message) {
    final text = context.rbText;
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.only(bottom: space.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(right: space.sm),
            child: Text('•', style: text.body),
          ),
          Expanded(child: Text(message, style: text.body)),
        ],
      ),
    );
  }

  Widget _brand(BuildContext context, String title, String tip) {
    final text = context.rbText;
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.only(bottom: space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: text.small.copyWith(fontWeight: FontWeight.w700)),
          SizedBox(height: space.xs),
          Text(tip, style: text.small),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: RbSize.categoryIconCircle,
                height: RbSize.categoryIconCircle,
                decoration: BoxDecoration(
                  color: colors.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  RbIcons.battery,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(AppTexts.batteryCardTitle, style: text.h3),
                ),
              ),
            ],
          ),
          SizedBox(height: space.md),
          Text(AppTexts.batteryCardIntro, style: text.body),
          SizedBox(height: space.md),
          _bullet(context, AppTexts.batteryTipUnrestricted),
          _bullet(context, AppTexts.batteryTipAutostart),
          _bullet(context, AppTexts.batteryTipRecents),
          SizedBox(height: space.sm),
          SizedBox(
            width: double.infinity,
            child: TapShrink(
              child: OutlinedButton(
                key: const Key('battery_open_settings'),
                onPressed: widget.onOpenBattery,
                child: const Text(AppTexts.batteryOpenBattery),
              ),
            ),
          ),
          SizedBox(height: space.sm),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              key: const Key('battery_open_app_info'),
              onPressed: widget.onOpenAppInfo,
              child: const Text(AppTexts.batteryOpenAppInfo),
            ),
          ),
          Semantics(
            button: true,
            expanded: _brandTipsOpen,
            child: InkWell(
              key: const Key('battery_brand_tips_toggle'),
              onTap: () => setState(() => _brandTipsOpen = !_brandTipsOpen),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        AppTexts.batteryBrandTipsTitle,
                        style: text.body.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Icon(
                      _brandTipsOpen ? RbIcons.collapse : RbIcons.expand,
                      size: RbSize.icon,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_brandTipsOpen) ...<Widget>[
            SizedBox(height: space.sm),
            _brand(
              context,
              AppTexts.batteryXiaomiTitle,
              AppTexts.batteryXiaomiTip,
            ),
            _brand(context, AppTexts.batteryOppoTitle, AppTexts.batteryOppoTip),
            _brand(
              context,
              AppTexts.batteryOtherTitle,
              AppTexts.batteryOtherTip,
            ),
            Text(
              AppTexts.batteryBrandNote,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
