/// Nomor kontak yang bisa dibuka di aplikasi telepon. Ekstensi
/// ("119 ext 8") menjadi jeda koma ("119,8"), sama dengan web, supaya tidak
/// terhubung ke nomor "1198".
class PhoneDial {
  const PhoneDial._({required this.uri, this.extension});

  static final RegExp _extensionPattern = RegExp(
    r'\s*(?:ext\.?|ekstensi)\s*(\d+)\s*$',
    caseSensitive: false,
  );
  static final RegExp _unexpected = RegExp(r'[^0-9+\s\-().]');
  static final RegExp _separators = RegExp(r'[^0-9+]');
  static final RegExp _digit = RegExp(r'\d');

  /// `null` bila isinya bukan nomor (tombol Telepon tidak ditampilkan).
  static PhoneDial? tryParse(String phone) {
    final RegExpMatch? match = _extensionPattern.firstMatch(phone);
    final String base = match == null ? phone : phone.substring(0, match.start);
    if (_unexpected.hasMatch(base)) {
      return null;
    }
    final String number = base.replaceAll(_separators, '');
    if (!_digit.hasMatch(number)) {
      return null;
    }
    final String? extension = match?.group(1);
    return PhoneDial._(
      uri: extension == null ? 'tel:$number' : 'tel:$number,$extension',
      extension: extension,
    );
  }

  final String uri;
  final String? extension;
}
