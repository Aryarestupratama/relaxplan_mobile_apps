/// Tema warna aplikasi (FR-P036). Nilai `id` sama dengan kolom server
/// `theme` dan `SettingsChoices.themes`; urutan sama dengan layar Tema.
enum RbThemeId {
  lavender('lavender'),
  ungu('ungu'),
  mawar('mawar'),
  mint('mint'),
  langit('langit'),
  persik('persik');

  const RbThemeId(this.id);

  /// Nilai yang disimpan (lokal dan server).
  final String id;

  /// Kosong atau tak dikenal menjadi bawaan `lavender` (OQ-P137).
  static RbThemeId fromId(String? value) {
    for (final RbThemeId theme in RbThemeId.values) {
      if (theme.id == value) {
        return theme;
      }
    }
    return RbThemeId.lavender;
  }
}
