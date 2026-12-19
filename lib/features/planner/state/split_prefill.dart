/// Isian awal formulir Bagi dengan AI yang dibawa dari layar asal (mis.
/// formulir tambah tugas). Dikirim sebagai `extra` rute, tidak lewat URL.
class SplitPrefill {
  const SplitPrefill({
    this.title = '',
    this.categoryId,
    this.deadline,
    this.estimateMinutes,
  });

  final String title;
  final String? categoryId;

  /// `YYYY-MM-DD`.
  final String? deadline;

  /// Estimasi total tugas dalam menit dari formulir tugas (FR-P012a); `null`
  /// bila kosong.
  final int? estimateMinutes;

  @override
  bool operator ==(Object other) =>
      other is SplitPrefill &&
      other.title == title &&
      other.categoryId == categoryId &&
      other.deadline == deadline &&
      other.estimateMinutes == estimateMinutes;

  @override
  int get hashCode => Object.hash(title, categoryId, deadline, estimateMinutes);
}
