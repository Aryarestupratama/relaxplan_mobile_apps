import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';

/// Nama tampilan satu tema warna (layar Tema dan baris Tema di Pengaturan).
String themeLabel(RbThemeId id) {
  switch (id) {
    case RbThemeId.lavender:
      return AppTexts.themeLavender;
    case RbThemeId.ungu:
      return AppTexts.themePurple;
    case RbThemeId.mawar:
      return AppTexts.themeRose;
    case RbThemeId.mint:
      return AppTexts.themeMint;
    case RbThemeId.langit:
      return AppTexts.themeSky;
    case RbThemeId.persik:
      return AppTexts.themePeach;
  }
}
