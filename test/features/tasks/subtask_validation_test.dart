import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/tasks/state/subtask_validation.dart';

void main() {
  test('nama kosong atau spasi saja ditolak', () {
    expect(SubtaskValidator.validate(''), isNotNull);
    expect(SubtaskValidator.validate('   '), isNotNull);
  });

  test('nama wajar diterima', () {
    expect(SubtaskValidator.validate('Kumpulkan referensi'), isNull);
  });

  test('batas 120 karakter: pas diterima, lebih ditolak', () {
    expect(SubtaskValidator.validate('a' * 120), isNull);
    expect(SubtaskValidator.validate('a' * 121), isNotNull);
  });

  test('emoji dihitung satu karakter', () {
    expect(SubtaskValidator.validate('😀' * 120), isNull);
    expect(SubtaskValidator.validate('😀' * 121), isNotNull);
  });
}
