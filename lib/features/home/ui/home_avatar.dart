import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/home/ui/home_header_button.dart';

/// Avatar di bar atas Beranda: huruf awal nama pengguna di lingkaran
/// lavender (ikon akun bila nama belum ada). Mengetuknya membuka Pengaturan
/// (mockup B; menggantikan ikon gerigi, OQ-P47).
class HomeAvatar extends StatelessWidget {
  const HomeAvatar({super.key, required this.name, required this.onTap});

  final String? name;
  final VoidCallback onTap;

  /// Huruf awal [name] dalam huruf besar, atau null bila nama kosong.
  static String? initialOf(String? name) {
    final String trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final String? initial = initialOf(name);

    return HomeHeaderButton(
      tooltip: AppTexts.settingsOpen,
      onTap: onTap,
      child: initial == null
          ? Icon(RbIcons.account, size: RbSize.iconSmall, color: colors.primary)
          : ExcludeSemantics(
              child: Text(
                initial,
                style: context.rbText.button.copyWith(color: colors.primary),
              ),
            ),
    );
  }
}
