import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Banner offline (CMP-P16): kartu `surfaceAlt`, ikon wifi-off di kotak
/// pastel, pesan menenangkan, dan tautan "Mengerti". Bukan galat: semua
/// fitur inti tetap jalan tanpa internet (Design bagian 4).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return SurfaceCard(
      key: const Key('offline_banner'),
      color: colors.surfaceAlt,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: RbSize.settingsIconBox,
              height: RbSize.settingsIconBox,
              decoration: BoxDecoration(
                color: colors.softLavender,
                borderRadius: RbRadius.input,
              ),
              child: Icon(
                RbIcons.offline,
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
                Semantics(
                  liveRegion: true,
                  child: Text(
                    AppTexts.offlineBannerMessage,
                    style: context.rbText.body,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: const Key('offline_banner_dismiss'),
                    onPressed: onDismiss,
                    child: const Text(AppTexts.offlineBannerAction),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
