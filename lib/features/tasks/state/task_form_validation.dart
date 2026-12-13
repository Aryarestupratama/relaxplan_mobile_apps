import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Hasil validasi formulir tugas; null berarti isian itu baik.
class TaskFormErrors {
  const TaskFormErrors({
    this.title,
    this.description,
    this.estimate,
    this.timeBlock,
  });

  final String? title;
  final String? description;
  final String? estimate;

  /// Galat blok waktu (jam mulai dan selesai), TASK-P072.
  final String? timeBlock;

  bool get hasAny =>
      title != null ||
      description != null ||
      estimate != null ||
      timeBlock != null;
}

/// Validasi formulir tugas. Hanya untuk kemudahan pengguna; server tetap
/// memvalidasi (RULE-P023). Batas panjang memakai nilai cadangan bernama
/// (RULE-P026) sampai `GET /config` dibaca klien.
abstract final class TaskFormValidator {
  static TaskFormErrors validate({
    required String title,
    required String description,
    required String estimateText,
    String? startTime,
    String? endTime,
  }) {
    return TaskFormErrors(
      title: _title(title),
      description: _description(description),
      estimate: _estimate(estimateText),
      timeBlock: _timeBlock(startTime, endTime),
    );
  }

  /// Estimasi dalam menit; null bila kosong atau bukan angka.
  static int? parseEstimate(String text) {
    final String trimmed = text.trim();
    return trimmed.isEmpty ? null : int.tryParse(trimmed);
  }

  static String? _title(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return AppTexts.errorTitleRequired;
    }
    if (_length(trimmed) > AppConstants.fallbackTitleMaxChars) {
      return AppTexts.errorTitleTooLong(AppConstants.fallbackTitleMaxChars);
    }
    return null;
  }

  static String? _description(String value) {
    if (_length(value.trim()) > AppConstants.fallbackDescriptionMaxChars) {
      return AppTexts.errorDescriptionTooLong(
        AppConstants.fallbackDescriptionMaxChars,
      );
    }
    return null;
  }

  static String? _estimate(String value) {
    if (value.trim().isEmpty) {
      return null;
    }
    final int? minutes = parseEstimate(value);
    if (minutes == null ||
        minutes < AppConstants.estimateMinMinutes ||
        minutes > AppConstants.estimateMaxMinutes) {
      return AppTexts.errorEstimateInvalid;
    }
    return null;
  }

  /// Blok waktu pada hari yang sama: jam selesai butuh jam mulai dan harus
  /// setelahnya (Schema ENT-P03, OQ-P36). Jam mulai saja diperbolehkan.
  static String? _timeBlock(String? start, String? end) {
    if (end == null) {
      return null;
    }
    if (start == null) {
      return AppTexts.errorTimeBlockNeedsStart;
    }
    final ({int hour, int minute})? from = FloatingTime.parseTime(start);
    final ({int hour, int minute})? to = FloatingTime.parseTime(end);
    if (from == null || to == null) {
      return AppTexts.errorTimeBlockOrder;
    }
    final int startMinutes = from.hour * 60 + from.minute;
    final int endMinutes = to.hour * 60 + to.minute;
    return endMinutes > startMinutes ? null : AppTexts.errorTimeBlockOrder;
  }

  /// Panjang dalam karakter (titik kode), bukan satuan UTF-16, agar emoji
  /// dihitung satu seperti di server.
  static int _length(String value) => value.runes.length;
}
