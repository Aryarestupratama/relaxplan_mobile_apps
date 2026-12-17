import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu profil di Pengaturan (mockup 36): huruf awal, nama, email akun, dan
/// tombol "Ubah profil". Belum ada rute server untuk mengubah profil
/// (OQ-P25, OQ-P94), jadi tombol hanya memanggil [onEdit].
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.profile, this.onEdit});

  final SessionProfile profile;
  final VoidCallback? onEdit;

  /// Huruf awal kata pertama nama, huruf besar (mis. "Dinda Pratiwi" →
  /// "D", sesuai mockup 36); kosong bila nama kosong.
  static String initialsOf(String name) {
    final List<String> words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(1)
        .toList();
    return words
        .map((w) => String.fromCharCode(w.runes.first))
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String name = profile.name.trim();
    final String initials = initialsOf(name);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: RbSize.touchTarget,
                height: RbSize.touchTarget,
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: initials.isEmpty
                    ? Icon(
                        RbIcons.account,
                        size: RbSize.icon,
                        color: colors.primary,
                      )
                    : ExcludeSemantics(
                        child: Text(
                          initials,
                          style: text.h3.copyWith(color: colors.primary),
                        ),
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
          SizedBox(height: space.xs),
          TextButton(
            key: const Key('profile_edit'),
            onPressed: onEdit,
            child: const Text(AppTexts.settingsEditProfile),
          ),
        ],
      ),
    );
  }
}
