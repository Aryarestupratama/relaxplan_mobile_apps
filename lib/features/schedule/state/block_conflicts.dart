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
  /// Kelompok blok yang saling bertumpuk (langsung atau berantai), masing-
  /// masing berisi sekurangnya dua ID, berurutan menurut jam mulai. Dua blok
  /// bertumpuk bila rentangnya beririsan; blok yang hanya bersentuhan
  /// (selesai tepat saat blok lain mulai) tidak bentrok.
  static List<List<String>> groups(List<BlockSpan> spans) {
    // Jam mulai sama: urutan masukan dipertahankan.
    final List<(int, BlockSpan)> sorted = spans.indexed.toList()
      ..sort(((int, BlockSpan) a, (int, BlockSpan) b) {
        final int byStart = a.$2.start.compareTo(b.$2.start);
        return byStart != 0 ? byStart : a.$1.compareTo(b.$1);
      });
    final List<List<String>> result = <List<String>>[];
    List<String> current = <String>[];
    int currentEnd = 0;
    void close() {
      if (current.length > 1) {
        result.add(current);
      }
    }

    for (final (int, BlockSpan) entry in sorted) {
      final BlockSpan span = entry.$2;
      if (current.isNotEmpty && span.start < currentEnd) {
        current.add(span.id);
        if (span.end > currentEnd) {
          currentEnd = span.end;
        }
      } else {
        close();
        current = <String>[span.id];
        currentEnd = span.end;
      }
    }
    close();
    return result;
  }

  /// ID blok yang bertumpuk dengan sekurangnya satu blok lain.
  static Set<String> detect(List<BlockSpan> spans) {
    return <String>{for (final List<String> group in groups(spans)) ...group};
  }
}
