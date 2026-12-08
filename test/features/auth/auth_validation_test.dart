import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/auth/state/auth_validation.dart';

void main() {
  group('email', () {
    test('kosong dan hanya spasi ditolak', () {
      expect(AuthValidator.email(''), AppTexts.errorEmailRequired);
      expect(AuthValidator.email('   '), AppTexts.errorEmailRequired);
    });

    test('bentuk salah ditolak', () {
      expect(AuthValidator.email('abc'), AppTexts.errorEmailInvalid);
      expect(AuthValidator.email('a@b'), AppTexts.errorEmailInvalid);
      expect(AuthValidator.email('a b@c.d'), AppTexts.errorEmailInvalid);
    });

    test('terlalu panjang ditolak', () {
      final String longEmail = '${'a' * 251}@b.cd';
      expect(AuthValidator.email(longEmail), AppTexts.errorEmailTooLong(255));
    });

    test('bentuk benar (dipangkas) lolos', () {
      expect(AuthValidator.email('  nama@contoh.test '), isNull);
    });
  });

  group('kata sandi', () {
    test('masuk hanya wajib diisi', () {
      expect(AuthValidator.passwordForSignIn(''), isNotNull);
      expect(AuthValidator.passwordForSignIn('a'), isNull);
    });

    test('daftar: minimal 8 dan maksimal 255', () {
      expect(AuthValidator.passwordForSignUp(''), isNotNull);
      expect(
        AuthValidator.passwordForSignUp('1234567'),
        AppTexts.errorPasswordTooShort(8),
      );
      expect(AuthValidator.passwordForSignUp('12345678'), isNull);
      expect(
        AuthValidator.passwordForSignUp('a' * 256),
        AppTexts.errorPasswordTooLong(255),
      );
    });
  });

  group('nama dan persetujuan', () {
    test('nama wajib dan maksimal 100', () {
      expect(AuthValidator.name('  '), AppTexts.errorNameRequired);
      expect(AuthValidator.name('a' * 101), AppTexts.errorNameTooLong(100));
      expect(AuthValidator.name('Dewi'), isNull);
    });

    test('persetujuan wajib dicentang', () {
      expect(AuthValidator.terms(accepted: false), isNotNull);
      expect(AuthValidator.terms(accepted: true), isNull);
    });
  });

  group('konfirmasi hapus akun', () {
    test('kata hapus diterima tanpa membedakan huruf dan spasi tepi', () {
      expect(AuthValidator.isDeleteConfirmed('hapus'), isTrue);
      expect(AuthValidator.isDeleteConfirmed('  Hapus '), isTrue);
      expect(AuthValidator.isDeleteConfirmed('HAPUS'), isTrue);
    });

    test('kata lain atau kosong ditolak', () {
      expect(AuthValidator.isDeleteConfirmed(''), isFalse);
      expect(AuthValidator.isDeleteConfirmed('hapu'), isFalse);
      expect(AuthValidator.isDeleteConfirmed('hapus akun'), isFalse);
    });
  });
}
