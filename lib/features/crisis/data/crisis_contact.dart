/// Satu kontak bantuan (API-M011). Tautan hanya `https`.
class CrisisContact {
  const CrisisContact({
    required this.name,
    this.phone,
    this.url,
    this.note,
    this.dummy = false,
  });

  /// `null` bila bukan objek atau tanpa nama.
  static CrisisContact? tryParse(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }
    final String? name = _text(json['name']);
    if (name == null) {
      return null;
    }
    final String? url = _text(json['url']);
    return CrisisContact(
      name: name,
      phone: _text(json['phone']),
      url: url != null && url.startsWith('https://') ? url : null,
      note: _text(json['note']),
      dummy: json['dummy'] == true,
    );
  }

  static String? _text(Object? value) {
    if (value is! String) {
      return null;
    }
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  final String name;
  final String? phone;
  final String? url;
  final String? note;

  /// Kontak contoh dari server pengembangan, bukan kontak sebenarnya.
  final bool dummy;

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'phone': phone,
    'url': url,
    'note': note,
    'dummy': dummy,
  };
}
