import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu profil di Pengaturan: nama dan email akun (hanya baca; belum ada
/// rute server untuk mengubah profil, OQ-P25).
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.profile});

  final SessionProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String name = profile.name.trim();

    return SurfaceCard(
      child: Row(
        children: <Widget>[
          Container(
            width: RbSize.touchTarget,
            height: RbSize.touchTarget,
            decoration: BoxDecoration(
              color: colors.softLavender,
              shape: BoxShape.circle,
            ),
            child: Icon(
              RbIcons.account,
              size: RbSize.icon,
              color: colors.primary,
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (name.isNotEmpty) Text(name, style: text.h3),
                Text(
                  profile.email,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
