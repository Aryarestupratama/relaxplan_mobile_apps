import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/crisis/state/phone_dial.dart';

void main() {
  test('ekstensi menjadi jeda koma', () {
    final PhoneDial? dial = PhoneDial.tryParse('119 ext 8');
    expect(dial?.uri, 'tel:119,8');
    expect(dial?.extension, '8');
    expect(PhoneDial.tryParse('119 Ext. 8')?.uri, 'tel:119,8');
    expect(PhoneDial.tryParse('119 ekstensi 8')?.uri, 'tel:119,8');
  });

  test('pemisah dibuang, tanda plus dipertahankan', () {
    final PhoneDial? dial = PhoneDial.tryParse('+62 (000) 000-000');
    expect(dial?.uri, 'tel:+62000000000');
    expect(dial?.extension, isNull);
  });

  test('isi yang bukan nomor ditolak', () {
    expect(PhoneDial.tryParse('hubungi admin'), isNull);
    expect(PhoneDial.tryParse('119 atau 112'), isNull);
    expect(PhoneDial.tryParse('+'), isNull);
    expect(PhoneDial.tryParse(''), isNull);
  });
}
