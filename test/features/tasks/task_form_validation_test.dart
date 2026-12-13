import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/tasks/state/task_form_validation.dart';

TaskFormErrors _validate({
  String title = 'Laporan',
  String description = '',
  String estimate = '',
  String? startTime,
  String? endTime,
}) {
  return TaskFormValidator.validate(
    title: title,
    description: description,
    estimateText: estimate,
    startTime: startTime,
    endTime: endTime,
  );
}

void main() {
  test('isian valid tidak menghasilkan galat', () {
    expect(_validate(estimate: '90').hasAny, isFalse);
  });

  test('nama kosong atau hanya spasi ditolak', () {
    expect(_validate(title: '   ').title, isNotNull);
  });

  test('nama melewati batas ditolak, tepat di batas diterima', () {
    final String atLimit = 'a' * AppConstants.fallbackTitleMaxChars;
    expect(_validate(title: atLimit).title, isNull);
    expect(_validate(title: '${atLimit}a').title, isNotNull);
  });

  test('emoji dihitung satu karakter', () {
    final String title = '😀' * AppConstants.fallbackTitleMaxChars;
    expect(_validate(title: title).title, isNull);
  });

  test('deskripsi melewati batas ditolak', () {
    final String tooLong = 'a' * (AppConstants.fallbackDescriptionMaxChars + 1);
    expect(_validate(description: tooLong).description, isNotNull);
  });

  test('estimasi: kosong boleh, 1 sampai 1440 boleh, selain itu ditolak', () {
    expect(_validate(estimate: '').estimate, isNull);
    expect(_validate(estimate: '1').estimate, isNull);
    expect(_validate(estimate: '1440').estimate, isNull);
    expect(_validate(estimate: '0').estimate, isNotNull);
    expect(_validate(estimate: '1441').estimate, isNotNull);
    expect(_validate(estimate: 'abc').estimate, isNotNull);
  });

  test('blok waktu: kosong, jam mulai saja, dan rentang valid diterima', () {
    expect(_validate().timeBlock, isNull);
    expect(_validate(startTime: '09:00').timeBlock, isNull);
    expect(_validate(startTime: '09:00', endTime: '09:01').timeBlock, isNull);
    expect(_validate(startTime: '00:00', endTime: '23:59').hasAny, isFalse);
  });

  test('blok waktu: jam selesai tanpa jam mulai ditolak', () {
    expect(_validate(endTime: '10:00').timeBlock, isNotNull);
    expect(_validate(endTime: '10:00').hasAny, isTrue);
  });

  test('blok waktu: jam selesai harus setelah jam mulai', () {
    expect(
      _validate(startTime: '10:00', endTime: '10:00').timeBlock,
      isNotNull,
    );
    expect(
      _validate(startTime: '10:00', endTime: '09:59').timeBlock,
      isNotNull,
    );
    expect(
      _validate(startTime: '23:30', endTime: '00:30').timeBlock,
      isNotNull,
    );
  });

  test('parseEstimate', () {
    expect(TaskFormValidator.parseEstimate(' 45 '), 45);
    expect(TaskFormValidator.parseEstimate(''), isNull);
    expect(TaskFormValidator.parseEstimate('x'), isNull);
  });
}
