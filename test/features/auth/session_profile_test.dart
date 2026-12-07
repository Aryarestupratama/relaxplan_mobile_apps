import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';

void main() {
  test('fromApi membaca objek user', () {
    final SessionProfile p = SessionProfile.fromApi(<String, Object?>{
      'name': 'Dewi',
      'email': 'dewi@example.test',
      'email_verified': true,
    });
    expect(p.name, 'Dewi');
    expect(p.email, 'dewi@example.test');
    expect(p.emailVerified, isTrue);
  });

  test('fromApi menolak bentuk yang salah', () {
    for (final Object? bad in <Object?>[
      null,
      'x',
      <String, Object?>{'name': 'a'},
      <String, Object?>{'name': 'a', 'email': 'b', 'email_verified': 'ya'},
    ]) {
      expect(
        () => SessionProfile.fromApi(bad),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.invalidResponse,
          ),
        ),
      );
    }
  });

  test('simpan lalu baca kembali sama', () {
    const SessionProfile p = SessionProfile(
      name: 'Dewi',
      email: 'dewi@example.test',
      emailVerified: false,
    );
    expect(SessionProfile.tryParseStored(p.toStorageJson()), p);
  });

  test('isi tersimpan yang rusak menjadi null', () {
    expect(SessionProfile.tryParseStored('bukan json'), isNull);
    expect(SessionProfile.tryParseStored('[]'), isNull);
    expect(SessionProfile.tryParseStored('{"name":"a"}'), isNull);
  });

  test('toString tidak memuat nama atau email', () {
    const SessionProfile p = SessionProfile(
      name: 'Dewi',
      email: 'dewi@example.test',
      emailVerified: true,
    );
    expect(p.toString(), isNot(contains('Dewi')));
    expect(p.toString(), isNot(contains('example.test')));
  });
}
