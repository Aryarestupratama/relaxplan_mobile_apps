import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tema (SCR-P38, mockup 37): pratinjau dan enam pilihan warna. Baru
/// halamannya (TASK-P106): pilihan hanya mengubah pratinjau, dan "Terapkan
/// tema" belum menyimpan atau mengubah tampilan aplikasi (TASK-P107, OQ-P95).
class ThemeScreen extends StatefulWidget {
  const ThemeScreen({super.key});

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  RbThemeSwatch _selected = RbThemeSwatch.lavender;

  static String _label(RbThemeSwatch swatch) {
    switch (swatch.id) {
      case 'ungu':
        return AppTexts.themePurple;
      case 'mawar':
        return AppTexts.themeRose;
      case 'mint':
        return AppTexts.themeMint;
      case 'langit':
        return AppTexts.themeSky;
      case 'persik':
        return AppTexts.themePeach;
      default:
        return AppTexts.themeLavender;
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;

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
                  _Preview(swatch: _selected),
                  SizedBox(height: space.lg),
                  for (final RbThemeSwatch option in RbThemeSwatch.all)
                    ...<Widget>[
                    _ThemeOption(
                      swatch: option,
                      label: _label(option),
                      selected: option.id == _selected.id,
                      onTap: () => setState(() => _selected = option),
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
                  onPressed: () => Snack.show(context, AppTexts.settingsSoon),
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
  const _Preview({required this.swatch});

  final RbThemeSwatch swatch;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Container(
      key: const Key('theme_preview'),
      padding: EdgeInsets.all(space.lg),
      decoration: BoxDecoration(
        color: swatch.soft,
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
                          color: swatch.primary,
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
                      child: Text(
                        AppTexts.themePreviewTask,
                        style: text.body,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: space.sm),
                AppChip(
                  label: AppTexts.themePreviewChip,
                  background: swatch.soft,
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
                backgroundColor: swatch.primary,
                foregroundColor: colors.onPrimary,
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
    required this.swatch,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final RbThemeSwatch swatch;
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
        key: Key('theme_option_${swatch.id}'),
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
                  color: swatch.primary,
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
