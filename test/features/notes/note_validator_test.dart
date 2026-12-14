import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/notes/data/note_draft.dart';

NoteFormErrors _check(String topic, [String body = '']) =>
    NoteValidator.validate(
      topic: topic,
      body: body,
      topicRequired: 'wajib',
      topicTooLong: 'panjang',
      bodyTooLong: 'isi panjang',
    );

void main() {
  test('topik wajib diisi', () {
    expect(_check('   ').topic, 'wajib');
    expect(_check('Topik').isEmpty, isTrue);
  });

  test('batas topik dan isi', () {
    expect(_check('a' * AppConstants.noteTopicMaxChars).topic, isNull);
    expect(_check('a' * (AppConstants.noteTopicMaxChars + 1)).topic, 'panjang');
    expect(
      _check('T', 'a' * (AppConstants.fallbackNoteMaxChars + 1)).body,
      'isi panjang',
    );
    expect(_check('T', 'a' * AppConstants.fallbackNoteMaxChars).body, isNull);
  });
}
