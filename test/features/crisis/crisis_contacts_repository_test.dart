import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/session_expired_signal.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/config/app_flavor.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact_list.dart';
import 'package:relaxplan/features/crisis/data/crisis_contacts_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Token implements TokenStorage {
  @override
  Future<String?> read() async => 'token-uji';

  @override
  Future<void> write(String value) async {}

  @override
  Future<void> clear() async {}
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this._respond);

  final ResponseBody Function() _respond;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _respond();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

Map<String, Object?> _list(String name) => <String, Object?>{
  'version': 'v1',
  'contacts': <Object?>[
    <String, Object?>{'name': name, 'phone': '119 ext 8', 'dummy': false},
  ],
};

final String _bundled = jsonEncode(_list('Bawaan'));

Future<CrisisContactsRepository> _repository(_Adapter adapter) async {
  return CrisisContactsRepository(
    api: ApiClient.create(
      config: AppConfig.parse(
        flavor: AppFlavor.prod,
        rawBaseUrl: 'https://example.test',
      ),
      tokenStorage: _Token(),
      sessionExpired: SessionExpiredSignal(),
      loadAppVersion: () async => '1.0.0',
      httpClientAdapter: adapter,
    ),
    preferences: await SharedPreferences.getInstance(),
    loadAsset: (String path) async => _bundled,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('tanpa salinan memakai daftar bawaan', () async {
    final repository = await _repository(_Adapter(() => _json(null)));
    final CrisisContactList list = await repository.readLocal();
    expect(list.contacts.single.name, 'Bawaan');
  });

  test('salinan rusak jatuh ke daftar bawaan', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.prefCrisisContacts: '{rusak',
    });
    final repository = await _repository(_Adapter(() => _json(null)));
    expect((await repository.readLocal()).contacts.single.name, 'Bawaan');
  });

  test('refresh menyimpan daftar server dengan token', () async {
    final adapter = _Adapter(
      () => _json(<String, Object?>{'data': _list('Server')}),
    );
    final repository = await _repository(adapter);

    expect(await repository.refresh(), isTrue);
    expect((await repository.readLocal()).contacts.single.name, 'Server');
    expect(adapter.requests.single.path, '/crisis-contacts');
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer token-uji',
    );
    // Isi sama: tidak dianggap berubah.
    expect(await repository.refresh(), isFalse);
  });

  test('daftar kosong dari server tidak menimpa salinan', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.prefCrisisContacts: jsonEncode(_list('Lama')),
    });
    final repository = await _repository(
      _Adapter(
        () => _json(<String, Object?>{
          'data': <String, Object?>{'version': 'v2', 'contacts': <Object?>[]},
        }),
      ),
    );

    expect(await repository.refresh(), isFalse);
    expect((await repository.readLocal()).contacts.single.name, 'Lama');
  });

  test('galat server membiarkan salinan lama', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.prefCrisisContacts: jsonEncode(_list('Lama')),
    });
    final repository = await _repository(
      _Adapter(() => _json(<String, Object?>{}, status: 500)),
    );

    expect(await repository.refresh(), isFalse);
    expect((await repository.readLocal()).contacts.single.name, 'Lama');
  });

  test('tautan selain https dan kontak tanpa nama dibuang', () {
    final CrisisContactList? list = CrisisContactList.tryParse(
      <String, Object?>{
        'contacts': <Object?>[
          <String, Object?>{'name': 'A', 'url': 'http://example.test'},
          <String, Object?>{'phone': '119'},
          'bukan objek',
        ],
      },
    );
    expect(list?.contacts.map((CrisisContact c) => c.name), <String>['A']);
    expect(list?.contacts.single.url, isNull);
  });

  // Pengaman rilis (RULE-P048): daftar bawaan tidak kosong dan bukan dummy.
  test('aset bawaan sah, bernomor, dan bukan dummy', () {
    final CrisisContactList? list = CrisisContactList.tryDecode(
      File(AppConstants.crisisFallbackAsset).readAsStringSync(),
    );
    expect(list, isNotNull);
    expect(list!.contacts.where((CrisisContact c) => c.dummy), isEmpty);
    expect(list.contacts.any((CrisisContact c) => c.phone != null), isTrue);
  });
}
