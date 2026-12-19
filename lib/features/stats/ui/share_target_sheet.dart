import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pilihan di sheet "Bagikan ke": sheet bagikan sistem (pengguna memilih
/// aplikasinya di sana) atau simpan ke galeri (FR-P054, OQ-P152).
enum RecapShareAction { system, gallery }

/// Sheet "Bagikan ke" untuk kartu rekap; mengembalikan pilihan pengguna, atau
/// `null` bila ditutup. Gambar baru dibuat setelah pengguna memilih
/// (RULE-P031).
Future<RecapShareAction?> showShareTargetSheet(BuildContext context) {
  return showModalBottomSheet<RecapShareAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // Pengurangan gerak: sheet langsung tampil (RULE-P055).
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => const _ShareTargetSheet(),
  );
}

class _ShareTargetSheet extends StatelessWidget {
  const _ShareTargetSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    void pickSystem() => Navigator.of(context).pop(RecapShareAction.system);
    void pickGallery() => Navigator.of(context).pop(RecapShareAction.gallery);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(AppTexts.shareSheetTitle, style: text.h3),
            ),
            SizedBox(height: space.md),
            Row(
              children: <Widget>[
                // Gambar kecil hiasan; bukan pratinjau berkas sungguhan.
                ExcludeSemantics(
                  child: Container(
                    width: RbSize.settingsIconBox,
                    height: RbSize.settingsRowHeight,
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.border),
                      borderRadius: RbRadius.input,
                    ),
                    child: Icon(RbIcons.shareStory, color: colors.primary),
                  ),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: Text(
                    AppTexts.shareFileName,
                    style: text.small.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
            SizedBox(height: space.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _Target(
                  key: const Key('share_to_story'),
                  icon: RbIcons.shareStory,
                  label: AppTexts.shareStory,
                  onTap: pickSystem,
                ),
                _Target(
                  key: const Key('share_to_whatsapp'),
                  icon: RbIcons.shareChat,
                  label: AppTexts.shareWhatsApp,
                  onTap: pickSystem,
                ),
                _Target(
                  key: const Key('share_to_message'),
                  icon: RbIcons.mail,
                  label: AppTexts.shareMessage,
                  onTap: pickSystem,
                ),
              ],
            ),
            SizedBox(height: space.md),
            Divider(height: 1, color: colors.hairline),
            ListTile(
              key: const Key('share_to_gallery'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(RbIcons.download),
              title: Text(AppTexts.shareSave, style: text.body),
              onTap: pickGallery,
            ),
            Divider(height: 1, color: colors.hairline),
            ListTile(
              key: const Key('share_to_other'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(RbIcons.shareMore),
              title: Text(AppTexts.shareOther, style: text.body),
              onTap: pickSystem,
            ),
            SizedBox(height: space.md),
            Container(
              padding: EdgeInsets.all(space.cardPadding),
              decoration: BoxDecoration(
                color: colors.surfaceAlt,
                borderRadius: RbRadius.card,
              ),
              child: Text(
                AppTexts.sharePrivacyNote,
                style: text.caption.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol bulat dengan label di bawahnya; empat berbagi lebar sama rata.
class _Target extends StatelessWidget {
  const _Target({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          borderRadius: RbRadius.card,
          child: Column(
            children: <Widget>[
              Container(
                width: RbSize.touchTarget,
                height: RbSize.touchTarget,
                decoration: BoxDecoration(
                  color: colors.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: colors.primary),
              ),
              SizedBox(height: context.rbSpace.xs),
              Text(
                label,
                textAlign: TextAlign.center,
                style: context.rbText.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
