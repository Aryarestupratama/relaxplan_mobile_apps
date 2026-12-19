import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/state/theme_labels.dart';
import 'package:relaxplan/features/settings/state/theme_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tema (SCR-P48, mockup 37): pratinjau dan enam pilihan warna. Memilih hanya
/// mengubah kartu pratinjau; "Terapkan tema" menyimpan dan menyinkronkan
/// pilihan, lalu seluruh aplikasi berganti (TASK-P141, FR-P036).
class ThemeScreen extends ConsumerStatefulWidget {
  const ThemeScreen({super.key});

  @override
  ConsumerState<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends ConsumerState<ThemeScreen> {
  /// Pilihan pengguna; null selama belum menyentuh, lalu mengikuti tema aktif.
  RbThemeId? _choice;
  bool _saving = false;

  Future<void> _apply(RbThemeId selected) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setTheme(selected.id);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    if (!ok) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final RbThemeId active = ref.watch(activeThemeProvider);
    final RbThemeId selected = _choice ?? active;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(AppTexts.themeTitle, style: text.h1),
                  ),
                  SizedBox(height: space.lg),
                  _Preview(theme: selected),
                  SizedBox(height: space.lg),
                  for (final RbThemeId option in RbThemeId.values) ...<Widget>[
                    _ThemeOption(
                      theme: option,
                      label: themeLabel(option),
                      selected: option == selected,
                      onTap: () => setState(() => _choice = option),
                    ),
                    SizedBox(height: space.sm),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.screenPadding,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('theme_apply'),
                  onPressed: _saving ? null : () => unawaited(_apply(selected)),
                  child: const Text(AppTexts.themeApply),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pratinjau: satu tugas contoh dan tombol utama dalam warna pilihan.
class _Preview extends StatelessWidget {
  const _Preview({required this.theme});

  final RbThemeId theme;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final RbColors palette = RbColors.of(theme);
    final text = context.rbText;
    final space = context.rbSpace;

    return Container(
      key: const Key('theme_preview'),
      padding: EdgeInsets.all(space.lg),
      decoration: BoxDecoration(
        color: palette.soft,
        borderRadius: RbRadius.panel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            AppTexts.themePreview,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.sm),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ExcludeSemantics(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: palette.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          RbIcons.check,
                          size: RbSize.iconSmall,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: space.sm),
                    Expanded(
                      child: Text(AppTexts.themePreviewTask, style: text.body),
                    ),
                  ],
                ),
                SizedBox(height: space.sm),
                AppChip(
                  label: AppTexts.themePreviewChip,
                  background: palette.soft,
                  dense: true,
                ),
              ],
            ),
          ),
          SizedBox(height: space.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('theme_preview_button'),
              style: FilledButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.onPrimary,
              ),
              onPressed: () {},
              child: const Text(AppTexts.themePreviewButton),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu pilihan tema: titik warna, nama, dan centang bila terpilih.
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.theme,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final RbThemeId theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: Key('theme_option_${theme.id}'),
        onTap: onTap,
        borderRadius: RbRadius.card,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: RbSize.settingsRowHeight,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: space.cardPadding,
            vertical: space.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.softLavender : colors.card,
            borderRadius: RbRadius.card,
            border: Border.all(
              color: selected ? colors.primary : colors.border,
              width: selected ? RbSize.borderWidthSelected : RbSize.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: RbColors.of(theme).primary,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: space.md),
              Expanded(child: Text(label, style: text.body)),
              if (selected)
                Icon(
                  RbIcons.check,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
