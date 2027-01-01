import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Banner offline (CMP-P16, mockup 45): satu baris `tint` berisi ikon
/// wifi-off, pesan menenangkan, dan tautan "Mengerti". Bukan galat: semua
/// fitur inti tetap jalan tanpa internet (Design bagian 4).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      key: const Key('offline_banner'),
      padding: EdgeInsets.only(left: space.md),
      decoration: BoxDecoration(
        color: colors.softPeach,
        borderRadius: RbRadius.bubble,
      ),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Icon(
              RbIcons.offline,
              size: RbSize.iconSmall,
              color: colors.primary,
            ),
          ),
          SizedBox(width: space.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: space.sm),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  AppTexts.offlineBannerMessage,
                  style: context.rbText.small,
                ),
              ),
            ),
          ),
          TextButton(
            key: const Key('offline_banner_dismiss'),
            onPressed: onDismiss,
            child: const Text(AppTexts.offlineBannerAction),
          ),
        ],
      ),
    );
  }
}
