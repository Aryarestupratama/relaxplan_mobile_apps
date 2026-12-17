import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Teks tampilan lampiran.
abstract final class AttachmentLabels {
  static const int _kb = 1024;
  static const int _mb = 1024 * 1024;

  /// "245 KB" atau "1,2 MB".
  static String size(int bytes) {
    if (bytes < _mb) {
      final int kb = bytes <= 0 ? 0 : (bytes + _kb - 1) ~/ _kb;
      return '$kb KB';
    }
    final String mb = (bytes / _mb).toStringAsFixed(1).replaceAll('.', ',');
    return '$mb MB';
  }

  static int get maxMb => AppConstants.attachmentFileMaxBytes ~/ _mb;

  /// Pesan untuk satu penolakan sisi klien (RULE-P040: tanpa nama berkas).
  static String problem(AttachmentProblem problem) {
    switch (problem) {
      case AttachmentProblem.unsupportedType:
        return AppTexts.attachmentsUnsupported;
      case AttachmentProblem.empty:
        return AppTexts.attachmentsEmptyFile;
      case AttachmentProblem.tooLarge:
        return AppTexts.attachmentsTooLarge(maxMb);
      case AttachmentProblem.limitReached:
        return AppTexts.attachmentsLimit(AppConstants.attachmentsPerItem);
      case AttachmentProblem.ownerMissing:
      case AttachmentProblem.fileUnreadable:
      case AttachmentProblem.invalidUrl:
      case AttachmentProblem.descriptionMissing:
      case AttachmentProblem.descriptionTooLong:
        return AppTexts.attachmentsUnreadable;
    }
  }
}
