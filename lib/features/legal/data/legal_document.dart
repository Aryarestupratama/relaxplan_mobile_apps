/// Satu blok teks hukum.
sealed class LegalBlock {
  const LegalBlock(this.text);

  final String text;
}

/// Judul bagian (`## ` di berkas aset).
final class LegalHeading extends LegalBlock {
  const LegalHeading(super.text);
}

/// Paragraf; baris berurutan tanpa baris kosong digabung.
final class LegalParagraph extends LegalBlock {
  const LegalParagraph(super.text);
}

/// Butir daftar (`- ` di berkas aset).
final class LegalBullet extends LegalBlock {
  const LegalBullet(super.text);
}

/// Teks hukum yang sudah diurai dari format ringkas: `# ` judul dokumen
/// (yang pertama dipakai), `## ` judul bagian, `- ` butir, baris kosong
/// memisahkan paragraf. Sengaja tanpa paket markdown (RULE-P060).
class LegalDocument {
  const LegalDocument({required this.title, required this.blocks});

  factory LegalDocument.parse(String source) {
    String title = '';
    final List<LegalBlock> blocks = <LegalBlock>[];
    final List<String> paragraph = <String>[];

    void flush() {
      if (paragraph.isNotEmpty) {
        blocks.add(LegalParagraph(paragraph.join(' ')));
        paragraph.clear();
      }
    }

    for (final String raw in source.split('\n')) {
      final String line = raw.trim();
      if (line.isEmpty) {
        flush();
      } else if (line.startsWith('## ')) {
        flush();
        blocks.add(LegalHeading(line.substring(3).trim()));
      } else if (line.startsWith('# ')) {
        flush();
        if (title.isEmpty) {
          title = line.substring(2).trim();
        }
      } else if (line.startsWith('- ')) {
        flush();
        blocks.add(LegalBullet(line.substring(2).trim()));
      } else {
        paragraph.add(line);
      }
    }
    flush();
    return LegalDocument(title: title, blocks: blocks);
  }

  final String title;
  final List<LegalBlock> blocks;
}
