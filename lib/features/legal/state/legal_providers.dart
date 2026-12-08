import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/legal/data/legal_document.dart';
import 'package:relaxplan/features/legal/data/legal_kind.dart';

/// Pembaca teks dari aset. Di-override pada pengujian.
final Provider<Future<String> Function(String path)> assetTextLoaderProvider =
    Provider<Future<String> Function(String path)>(
      (ref) =>
          (String path) => rootBundle.loadString(path),
    );

/// Teks hukum yang sudah diurai, menurut jenisnya. Tanpa percobaan ulang
/// otomatis (`retry`): aset ada di perangkat, jadi mengulang tidak membantu
/// dan layar akan terus tampak memuat; galat langsung tampil dengan tombol
/// "Coba lagi".
final legalDocumentProvider = FutureProvider.family<LegalDocument, LegalKind>((
  ref,
  kind,
) async {
  final String source = await ref.watch(assetTextLoaderProvider)(
    kind.assetPath,
  );
  return LegalDocument.parse(source);
}, retry: (retryCount, error) => null);
