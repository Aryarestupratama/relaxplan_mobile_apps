import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';

/// Kuota lampiran dari `GET /relaxplan/attachments/quota` (API-P011).
class AttachmentQuota {
  const AttachmentQuota({
    required this.usedBytes,
    required this.limitBytes,
    required this.fileMaxBytes,
    required this.perItemMax,
    required this.linksPerItemMax,
  });

  /// Nilai cadangan (sama dengan batas server saat ini) bila kuota belum
  /// pernah dibaca, mis. saat offline.
  const AttachmentQuota.fallback()
    : usedBytes = 0,
      limitBytes = AppConstants.attachmentQuotaBytes,
      fileMaxBytes = AppConstants.attachmentFileMaxBytes,
      perItemMax = AppConstants.attachmentsPerItem,
      linksPerItemMax = AppConstants.linksPerItem;

  final int usedBytes;
  final int limitBytes;
  final int fileMaxBytes;
  final int perItemMax;
  final int linksPerItemMax;

  int get remainingBytes => limitBytes > usedBytes ? limitBytes - usedBytes : 0;

  /// Bentuk `data.quota` pada API-P004 dan P011; `null` bila tidak sesuai
  /// kontrak.
  static AttachmentQuota? fromJson(Object? raw) {
    if (raw is! Map<String, Object?>) {
      return null;
    }
    final JsonMap d = raw;
    final Object? used = d['used_bytes'];
    final Object? limit = d['limit_bytes'];
    final Object? fileMax = d['file_max_bytes'];
    final Object? perItem = d['per_item_max'];
    final Object? links = d['links_per_item_max'];
    if (used is! int ||
        limit is! int ||
        fileMax is! int ||
        perItem is! int ||
        links is! int) {
      return null;
    }
    return AttachmentQuota(
      usedBytes: used,
      limitBytes: limit,
      fileMaxBytes: fileMax,
      perItemMax: perItem,
      linksPerItemMax: links,
    );
  }
}
