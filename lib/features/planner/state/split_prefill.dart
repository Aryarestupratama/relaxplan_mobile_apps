/// Isian awal formulir Bagi dengan AI yang dibawa dari layar asal (mis.
/// formulir tambah tugas). Dikirim sebagai `extra` rute, tidak lewat URL.
class SplitPrefill {
  const SplitPrefill({this.title = '', this.categoryId, this.deadline});

  final String title;
  final String? categoryId;

  /// `YYYY-MM-DD`.
  final String? deadline;

  @override
  bool operator ==(Object other) =>
      other is SplitPrefill &&
      other.title == title &&
      other.categoryId == categoryId &&
      other.deadline == deadline;

  @override
  int get hashCode => Object.hash(title, categoryId, deadline);
}
