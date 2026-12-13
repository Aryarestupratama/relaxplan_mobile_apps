/// Rentang satu blok waktu pada satu hari, dalam menit sejak pukul 00.00.
class BlockSpan {
  const BlockSpan({required this.id, required this.start, required this.end});

  /// ID tugas pemilik blok.
  final String id;
  final int start;

  /// Selalu lebih besar dari [start].
  final int end;
}

/// Deteksi blok yang bertumpuk (FR-P022). Fungsi murni; hanya saran, tidak
/// pernah memblokir (RULE-P052, PRD prinsip "mengingatkan, bukan memblokir").
abstract final class BlockConflicts {
  /// ID blok yang bertumpuk dengan sekurangnya satu blok lain. Dua blok
  /// bertumpuk bila rentangnya beririsan; blok yang hanya bersentuhan
  /// (selesai tepat saat blok lain mulai) tidak bentrok.
  static Set<String> detect(List<BlockSpan> spans) {
    final List<BlockSpan> sorted = List<BlockSpan>.of(spans)
      ..sort((BlockSpan a, BlockSpan b) => a.start.compareTo(b.start));
    final Set<String> conflicting = <String>{};
    for (int i = 0; i < sorted.length; i++) {
      for (int j = i + 1; j < sorted.length; j++) {
        // Terurut menurut mulai: bila blok j mulai setelah blok i selesai,
        // blok berikutnya juga tidak akan beririsan dengan i.
        if (sorted[j].start >= sorted[i].end) {
          break;
        }
        conflicting
          ..add(sorted[i].id)
          ..add(sorted[j].id);
      }
    }
    return conflicting;
  }
}
