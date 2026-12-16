import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:relaxplan/features/attachments/data/attachment_file_store.dart';

/// Penyimpanan berkas lampiran di folder dukungan aplikasi (privat,
/// RULE-P031). Di-override pada pengujian dengan folder sementara.
final Provider<AttachmentFileStore> attachmentFileStoreProvider =
    Provider<AttachmentFileStore>(
      (ref) => AttachmentFileStore(getApplicationSupportDirectory),
    );
