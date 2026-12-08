/// Teks hukum yang dibundel di aplikasi (RULE-P054): dibaca dari aset,
/// jadi bisa dibuka tanpa internet dan sebelum masuk.
enum LegalKind {
  terms('assets/texts/terms.md'),
  privacy('assets/texts/privacy.md');

  const LegalKind(this.assetPath);

  final String assetPath;
}
