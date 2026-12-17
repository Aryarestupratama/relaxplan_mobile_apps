import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/attachments/data/attachment_quota.dart';
import 'package:relaxplan/features/attachments/state/attachment_providers.dart';

/// Kuota lampiran dari server saat sheet Lampiran dibuka. Offline atau gagal:
/// nilai cadangan (kuota dianggap belum penuh; server tetap yang memutuskan).
final attachmentQuotaProvider = FutureProvider.autoDispose<AttachmentQuota>((
  ref,
) async {
  try {
    return await ref.watch(attachmentRepositoryProvider).fetchQuota();
  } on Object {
    return const AttachmentQuota.fallback();
  }
});
