import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';

/// Baris profil di Pengaturan (mockup 36): huruf awal, nama, email akun, dan
/// panah. Mengetuk baris memanggil [onEdit] ("Ubah profil").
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

    return Semantics(
      button: onEdit != null,
      hint: onEdit == null ? null : AppTexts.settingsEditProfile,
      child: InkWell(
        key: const Key('profile_edit'),
        onTap: onEdit,
        child: Padding(
          padding: EdgeInsets.all(space.lg),
          child: Row(
            children: <Widget>[
              Container(
                width: RbSize.touchTarget,
                height: RbSize.touchTarget,
                decoration: BoxDecoration(
                  color: colors.soft,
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
                    if (name.isNotEmpty)
                      Text(
                        name,
                        style: text.small.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      profile.email,
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (onEdit != null) ...<Widget>[
                SizedBox(width: space.sm),
                Icon(
                  RbIcons.chevronRight,
                  size: RbSize.iconSmall,
                  color: colors.textMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
