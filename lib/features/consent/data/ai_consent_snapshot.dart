import 'package:relaxplan/core/api/json_map.dart';

/// Teks consent AI Relaxplan dari server (FR-P002). Teks dan versinya
/// tidak digandakan di klien.
class AiConsentDocument {
  const AiConsentDocument({
    required this.title,
    required this.text,
    required this.version,
  });

  final String title;
  final String text;
  final int version;

  static AiConsentDocument? tryParse(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }
    final Object? title = json['title'];
    final Object? text = json['text'];
    final Object? version = json['version'];
    if (title is! String || text is! String || version is! int) {
      return null;
    }
    if (text.trim().isEmpty) {
      return null;
    }
    return AiConsentDocument(title: title, text: text, version: version);
  }
}

/// Status persetujuan milik pengguna. `granted` sudah memperhitungkan versi
/// teks terbaru: versi lama dianggap belum setuju.
class AiConsentState {
  const AiConsentState({
    required this.granted,
    required this.acceptedVersion,
    required this.requiredVersion,
  });

  final bool granted;
  final int? acceptedVersion;
  final int requiredVersion;

  static AiConsentState? tryParse(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }
    final Object? granted = json['granted'];
    final Object? accepted = json['accepted_version'];
    final Object? required = json['required_version'];
    if (granted is! bool || required is! int) {
      return null;
    }
    return AiConsentState(
      granted: granted,
      acceptedVersion: accepted is int ? accepted : null,
      requiredVersion: required,
    );
  }
}

/// Teks dan status dari `GET /relaxplan/consent`.
class AiConsentSnapshot {
  const AiConsentSnapshot({required this.document, required this.state});

  final AiConsentDocument document;
  final AiConsentState state;

  static AiConsentSnapshot? tryParse(JsonMap data) {
    final AiConsentDocument? document = AiConsentDocument.tryParse(data['ai']);
    final AiConsentState? state = AiConsentState.tryParse(data['state']);
    if (document == null || state == null) {
      return null;
    }
    return AiConsentSnapshot(document: document, state: state);
  }

  AiConsentSnapshot withState(AiConsentState next) =>
      AiConsentSnapshot(document: document, state: next);
}
