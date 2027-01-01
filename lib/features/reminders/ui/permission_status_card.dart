import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Keadaan satu izin pada [PermissionStatusCard].
enum PermissionCardStatus { checking, active, inactive }

/// Kartu penjelasan satu izin (FR-P011): ikon, judul, status berupa teks
/// dan ikon (bukan warna saja, RULE-P052), penjelasan, dan satu tombol aksi
/// yang hanya tampil bila izin belum aktif. Penjelasan selalu terlihat
/// sebelum tombol yang meminta izin (RULE-P074).
class PermissionStatusCard extends StatelessWidget {
  const PermissionStatusCard({
    required this.icon,
    required this.title,
    required this.status,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.prominent = true,
    super.key,
  });

  final IconData icon;
  final String title;
  final PermissionCardStatus status;
  final String message;

  /// Tombol aksi; tidak tampil bila [actionLabel] atau [onAction] kosong.
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  /// `true`: tombol terisi; `false`: tombol bergaris (izin opsional).
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? label = actionLabel;
    final VoidCallback? tap = onAction;

    final Widget chip = switch (status) {
      PermissionCardStatus.checking => const AppChip(
        label: AppTexts.permissionChecking,
      ),
      PermissionCardStatus.active => AppChip(
        label: AppTexts.permissionActive,
        icon: RbIcons.check,
        background: colors.softMint,
      ),
      PermissionCardStatus.inactive => AppChip(
        label: AppTexts.permissionInactive,
        icon: RbIcons.errorField,
        background: colors.softPeach,
      ),
    };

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
                  icon,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: text.h3),
                ),
              ),
              SizedBox(width: space.sm),
              chip,
            ],
          ),
          SizedBox(height: space.md),
          Text(message, style: text.body),
          if (label != null && tap != null) ...<Widget>[
            SizedBox(height: space.md),
            SizedBox(
              width: double.infinity,
              child: prominent
                  ? TapShrink(
                      child: FilledButton(
                        key: actionKey,
                        onPressed: tap,
                        child: Text(label),
                      ),
                    )
                  : TapShrink(
                      child: OutlinedButton(
                        key: actionKey,
                        onPressed: tap,
                        child: Text(label),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
