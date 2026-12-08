import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/legal/data/legal_document.dart';

void main() {
  group('LegalDocument.parse', () {
    test('judul, bagian, paragraf, dan butir', () {
      final LegalDocument doc = LegalDocument.parse(
        '# Judul\n'
        '\n'
        'Pembuka satu\n'
        'lanjutan baris.\n'
        '\n'
        '## Bagian A\n'
        '- butir satu\n'
        '- butir dua\n'
        '\n'
        'Penutup.\n',
      );

      expect(doc.title, 'Judul');
      expect(doc.blocks.map((b) => b.runtimeType), <Type>[
        LegalParagraph,
        LegalHeading,
        LegalBullet,
        LegalBullet,
        LegalParagraph,
      ]);
      expect(doc.blocks[0].text, 'Pembuka satu lanjutan baris.');
      expect(doc.blocks[1].text, 'Bagian A');
      expect(doc.blocks[2].text, 'butir satu');
      expect(doc.blocks[4].text, 'Penutup.');
    });

    test('akhir baris Windows dan spasi tepi tidak terbawa', () {
      final LegalDocument doc = LegalDocument.parse(
        '# Judul  \r\n\r\n## Bagian \r\nIsi.\r\n',
      );

      expect(doc.title, 'Judul');
      expect(doc.blocks[0].text, 'Bagian');
      expect(doc.blocks[1].text, 'Isi.');
    });

    test('judul dokumen kedua diabaikan; teks kosong menghasilkan kosong', () {
      expect(LegalDocument.parse('# A\n# B\n').title, 'A');
      final LegalDocument empty = LegalDocument.parse('');
      expect(empty.title, isEmpty);
      expect(empty.blocks, isEmpty);
    });
  });
}
