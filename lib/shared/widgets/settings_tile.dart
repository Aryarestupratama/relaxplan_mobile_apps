import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Baris pengaturan (CMP-P13; bernama `SettingsTile` karena `SettingsRow`
/// sudah dipakai kelas data Drift): kotak ikon pastel, judul, keterangan nilai,
/// dan panah atau [trailing] (mis. saklar). Tinggi minimal 56dp dan tumbuh
/// mengikuti ukuran teks. Tanpa [onTap] baris hanya menampilkan informasi.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.trailing,
    this.danger = false,
    this.tone,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  /// Mengganti panah di ujung kanan (mis. saklar).
  final Widget? trailing;

  /// Judul dan ikon memakai warna `danger` (hanya untuk Hapus akun).
  final bool danger;

  /// Warna kotak ikon (pastel); bawaan lavender. Makna tetap dari ikon dan
  /// teks, bukan warna (RULE-P046).
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? subtitle = value;
    final VoidCallback? tap = onTap;
    final Color accent = danger ? colors.danger : colors.primary;
    final Widget? end =
        trailing ??
        (tap == null
            ? null
            : Icon(
                RbIcons.chevronRight,
                size: RbSize.iconSmall,
                color: colors.textMuted,
              ));

    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: RbSize.settingsRowHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: space.cardPadding,
          vertical: space.sm,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: RbSize.settingsIconBox,
              height: RbSize.settingsIconBox,
              decoration: BoxDecoration(
                color: danger
                    ? colors.surfaceAlt
                    : (tone ?? colors.softLavender),
                borderRadius: RbRadius.card,
              ),
              child: Icon(icon, size: RbSize.iconSmall, color: accent),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: text.body.copyWith(color: accent)),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: text.small.copyWith(color: colors.textSecondary),
                    ),
                ],
              ),
            ),
            if (end != null) ...<Widget>[SizedBox(width: space.sm), end],
          ],
        ),
      ),
    );

    if (tap == null) {
      return content;
    }
    // Peran tombol hanya bila tanpa kontrol lain di baris (mis. saklar), agar
    // gabungan semantiknya tidak ganda.
    return Semantics(
      button: trailing == null,
      child: InkWell(onTap: tap, child: content),
    );
  }
}
