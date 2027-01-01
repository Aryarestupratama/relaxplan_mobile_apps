import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/state/theme_labels.dart';
import 'package:relaxplan/features/settings/state/theme_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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
    // Dua kolom (mockup 37); satu kolom saat teks diperbesar.
    final int columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 1 : 2;
    const List<RbThemeId> options = RbThemeId.values;

    return Scaffold(
      backgroundColor: context.rbColors.surfaceAlt,
      appBar: AppBar(backgroundColor: context.rbColors.surfaceAlt),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(AppTexts.themeTitle, style: text.h2),
                  ),
                  SizedBox(height: space.lg),
                  SoftPanel(
                    padding: EdgeInsets.all(space.lg),
                    child: _Preview(theme: selected),
                  ),
                  SizedBox(height: space.md),
                  for (int i = 0; i < options.length; i += columns) ...<Widget>[
                    if (i > 0) SizedBox(height: space.sm),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: space.sm,
                        children: <Widget>[
                          for (int j = i; j < i + columns; j++)
                            Expanded(
                              child: j < options.length
                                  ? _ThemeOption(
                                      theme: options[j],
                                      label: themeLabel(options[j]),
                                      selected: options[j] == selected,
                                      onTap: () =>
                                          setState(() => _choice = options[j]),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: RbRadius.pill,
                    boxShadow: RbShadow.panel(context.rbColors),
                  ),
                  child: TapShrink(
                    child: FilledButton(
                      key: const Key('theme_apply'),
                      onPressed: _saving
                          ? null
                          : () => unawaited(_apply(selected)),
                      child: const Text(AppTexts.themeApply),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pratinjau: satu tugas contoh dan tombol utama dalam warna pilihan.
class _Preview extends StatelessWidget {
  const _Preview({required this.theme});

  final RbThemeId theme;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final RbColors palette = RbColors.of(theme);
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      key: const Key('theme_preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          AppTexts.themePreview,
          style: text.caption.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: space.md),
        Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Container(
                width: RbSize.iconSmall,
                height: RbSize.iconSmall,
                decoration: BoxDecoration(
                  color: palette.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  RbIcons.check,
                  size: RbSize.iconTiny,
                  color: palette.onPrimary,
                ),
              ),
            ),
            SizedBox(width: space.sm),
            Expanded(
              child: Text(
                AppTexts.themePreviewTask,
                style: text.small.copyWith(
                  color: colors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: space.sm),
            AppChip(
              label: AppTexts.themePreviewChip,
              background: palette.soft,
              dense: true,
            ),
          ],
        ),
        SizedBox(height: space.md),
        TapShrink(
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
    );
  }
}

/// Kartu satu pilihan tema: dua titik warna, nama, dan bila terpilih tepi
/// serta centang.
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
    final RbColors palette = RbColors.of(theme);

    Widget dot(Color color) => Container(
      width: RbSize.iconSmall,
      height: RbSize.iconSmall,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: RbRadius.group,
          boxShadow: RbShadow.card(colors),
        ),
        child: Material(
          color: colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: RbRadius.group,
            side: BorderSide(
              color: selected ? colors.primary : Colors.transparent,
              width: RbSize.borderWidthSelected,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('theme_option_${theme.id}'),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      dot(palette.primary),
                      SizedBox(width: space.xs),
                      dot(palette.soft),
                      const Spacer(),
                      // Tempatnya selalu ada agar tinggi kartu tetap.
                      Visibility.maintain(
                        visible: selected,
                        child: Container(
                          width: RbSize.iconSmall,
                          height: RbSize.iconSmall,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            RbIcons.check,
                            size: RbSize.iconTiny,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: space.lg),
                  Text(
                    label,
                    style: text.small.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
