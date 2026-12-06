import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_config.dart';
import 'package:relaxplan/core/config/app_flavor.dart';

void main() {
  group('AppConfig.parse', () {
    test('menolak URL kosong', () {
      expect(
        () => AppConfig.parse(flavor: AppFlavor.dev, rawBaseUrl: ''),
        throwsA(isA<AppConfigException>()),
      );
    });

    test('dev menerima http dan menambah /api/v1', () {
      final AppConfig config = AppConfig.parse(
        flavor: AppFlavor.dev,
        rawBaseUrl: 'http://10.0.2.2:8000',
      );
      expect(config.apiBaseUrl.toString(), 'http://10.0.2.2:8000/api/v1');
    });

    test('prod menolak http', () {
      expect(
        () => AppConfig.parse(
          flavor: AppFlavor.prod,
          rawBaseUrl: 'http://relaxboss.my.id',
        ),
        throwsA(isA<AppConfigException>()),
      );
    });

    test('prod menerima https dengan garis miring di akhir', () {
      final AppConfig config = AppConfig.parse(
        flavor: AppFlavor.prod,
        rawBaseUrl: 'https://relaxboss.my.id/',
      );
      expect(config.apiBaseUrl.toString(), 'https://relaxboss.my.id/api/v1');
    });

    test('menolak URL yang sudah berisi jalur', () {
      expect(
        () => AppConfig.parse(
          flavor: AppFlavor.dev,
          rawBaseUrl: 'http://10.0.2.2:8000/api/v1',
        ),
        throwsA(isA<AppConfigException>()),
      );
    });
  });
}
