import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/features/consent/data/ai_consent_repository.dart';
import 'package:relaxplan/features/consent/data/ai_consent_snapshot.dart';

final Provider<AiConsentRepository> aiConsentRepositoryProvider =
    Provider<AiConsentRepository>(
      (ref) => AiConsentRepository(ref.watch(apiClientProvider)),
    );

/// Teks dan status consent AI. Dibaca dari server setiap gerbang dibuka
/// (autoDispose), supaya versi teks yang naik langsung terlihat. Tanpa
/// percobaan ulang otomatis (RULE-P044): galat tampil dengan "Coba lagi".
final AsyncNotifierProvider<AiConsentController, AiConsentSnapshot>
aiConsentProvider = AsyncNotifierProvider.autoDispose(
  AiConsentController.new,
  retry: (retryCount, error) => null,
);

class AiConsentController extends AsyncNotifier<AiConsentSnapshot> {
  @override
  Future<AiConsentSnapshot> build() {
    return ref.watch(aiConsentRepositoryProvider).fetch();
  }

  /// Mencatat persetujuan. Mengembalikan `null` bila berhasil, atau
  /// pengecualian yang sudah aman ditampilkan (state tidak berubah, jadi
  /// teks tetap tampil dan pengguna dapat mencoba lagi).
  Future<Object?> accept() async {
    final AiConsentSnapshot? current = state.value;
    if (current == null) {
      return StateError('Teks consent belum dimuat.');
    }
    try {
      final AiConsentState next = await ref
          .read(aiConsentRepositoryProvider)
          .accept();
      if (ref.mounted) {
        state = AsyncData<AiConsentSnapshot>(current.withState(next));
      }
      return null;
    } on Exception catch (error) {
      return error;
    }
  }
}
