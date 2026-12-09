import 'dart:convert';

import 'package:relaxplan/features/crisis/data/crisis_contact.dart';

/// Daftar kontak bantuan beserta versinya. Bentuk JSON sama dengan isi
/// `data` pada `GET /crisis-contacts`, aset fallback, dan salinan lokal.
class CrisisContactList {
  const CrisisContactList({required this.version, required this.contacts});

  /// `null` bila tidak ada satu pun kontak yang sah. Daftar kosong tidak
  /// pernah dianggap sah agar salinan yang baik tidak tertimpa.
  static CrisisContactList? tryParse(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }
    final Object? items = json['contacts'];
    if (items is! List<Object?>) {
      return null;
    }
    final List<CrisisContact> contacts = items
        .map(CrisisContact.tryParse)
        .nonNulls
        .toList(growable: false);
    if (contacts.isEmpty) {
      return null;
    }
    final Object? version = json['version'];
    return CrisisContactList(
      version: version is String ? version : '',
      contacts: contacts,
    );
  }

  /// Seperti [tryParse] untuk teks; teks rusak menghasilkan `null`.
  static CrisisContactList? tryDecode(String source) {
    try {
      return tryParse(jsonDecode(source));
    } on FormatException {
      return null;
    }
  }

  final String version;
  final List<CrisisContact> contacts;

  String encode() => jsonEncode(<String, Object?>{
    'version': version,
    'contacts': contacts.map((CrisisContact c) => c.toJson()).toList(),
  });
}
