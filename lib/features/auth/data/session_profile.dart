import 'dart:convert';

import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

/// Ringkasan akun yang disimpan di perangkat agar aplikasi tetap bisa
/// dibuka tanpa internet: nama, email, dan status verifikasi email.
///
/// Tidak memuat ID, peran, atau token (server memang tidak mengirim ID,
/// OQ-P12). Disimpan hanya di penyimpanan aman (RULE-P031).
class SessionProfile {
  const SessionProfile({
    required this.name,
    required this.email,
    required this.emailVerified,
  });

  /// Membaca objek `user` dari respons API (`UserSummaryResource`).
  /// Bentuk yang tidak sesuai kontrak menjadi [ApiException] `invalidResponse`.
  factory SessionProfile.fromApi(Object? raw) {
    if (raw is Map<String, Object?>) {
      final Object? name = raw['name'];
      final Object? email = raw['email'];
      final Object? verified = raw['email_verified'];
      if (name is String && email is String && verified is bool) {
        return SessionProfile(
          name: name,
          email: email,
          emailVerified: verified,
        );
      }
    }
    throw const ApiException(
      kind: ApiErrorKind.invalidResponse,
      message: AppTexts.errorGeneric,
    );
  }

  /// Membaca hasil [toStorageJson]; `null` bila isinya rusak.
  static SessionProfile? tryParseStored(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        final Object? name = decoded['name'];
        final Object? email = decoded['email'];
        final Object? verified = decoded['email_verified'];
        if (name is String && email is String && verified is bool) {
          return SessionProfile(
            name: name,
            email: email,
            emailVerified: verified,
          );
        }
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  final String name;
  final String email;
  final bool emailVerified;

  SessionProfile copyWith({bool? emailVerified}) {
    return SessionProfile(
      name: name,
      email: email,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }

  String toStorageJson() {
    return jsonEncode(<String, Object?>{
      'name': name,
      'email': email,
      'email_verified': emailVerified,
    });
  }

  @override
  bool operator ==(Object other) {
    return other is SessionProfile &&
        other.name == name &&
        other.email == email &&
        other.emailVerified == emailVerified;
  }

  @override
  int get hashCode => Object.hash(name, email, emailVerified);

  /// Tanpa nama dan email: objek ini tidak boleh bocor ke log (RULE-P040).
  @override
  String toString() => 'SessionProfile(emailVerified: $emailVerified)';
}
