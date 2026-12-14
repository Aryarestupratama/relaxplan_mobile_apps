import 'package:relaxplan/core/config/app_constants.dart';

/// Isian catatan dari formulir (FR-P030). Isinya tidak boleh masuk log
/// (RULE-P040).
class NoteDraft {
  const NoteDraft({
    required this.noteDate,
    required this.topic,
    this.body,
    this.taskId,
    this.categoryId,
    this.understanding,
  });

  /// Tanggal mengambang `YYYY-MM-DD` (RULE-P033).
  final String noteDate;
  final String topic;
  final String? body;
  final String? taskId;
  final String? categoryId;

  /// 1 Masih bingung, 2 Cukup paham, 3 Paham sekali; hanya refleksi.
  final int? understanding;
}

/// Galat isian catatan; null berarti sah.
class NoteFormErrors {
  const NoteFormErrors({this.topic, this.body});

  final String? topic;
  final String? body;

  bool get isEmpty => topic == null && body == null;
}

/// Validasi klien (RULE-P023: server tetap memeriksa).
abstract final class NoteValidator {
  static NoteFormErrors validate({
    required String topic,
    required String body,
    required String topicRequired,
    required String topicTooLong,
    required String bodyTooLong,
  }) {
    final String t = topic.trim();
    String? topicError;
    if (t.isEmpty) {
      topicError = topicRequired;
    } else if (t.length > AppConstants.noteTopicMaxChars) {
      topicError = topicTooLong;
    }
    final String? bodyError =
        body.trim().length > AppConstants.fallbackNoteMaxChars
        ? bodyTooLong
        : null;
    return NoteFormErrors(topic: topicError, body: bodyError);
  }
}
