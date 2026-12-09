import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_version.dart';

void main() {
  test('lebih lama dari minimum', () {
    expect(AppVersion.isOlder('0.1.0', '0.2.0'), isTrue);
    expect(AppVersion.isOlder('0.1.0', '1.0.0'), isTrue);
    expect(AppVersion.isOlder('0.1.0', '0.1.1'), isTrue);
    expect(AppVersion.isOlder('0.9.0', '0.10.0'), isTrue);
  });

  test('sama atau lebih baru tidak lama', () {
    expect(AppVersion.isOlder('0.1.0', '0.1.0'), isFalse);
    expect(AppVersion.isOlder('1.0.0', '0.9.9'), isFalse);
    expect(AppVersion.isOlder('0.1.0', '0.0.0'), isFalse);
  });

  test('bagian yang tidak ditulis dianggap nol, akhiran diabaikan', () {
    expect(AppVersion.isOlder('1.0.0', '1'), isFalse);
    expect(AppVersion.isOlder('1', '1.0.1'), isTrue);
    expect(AppVersion.isOlder('0.1.0+7', '0.1.0'), isFalse);
    expect(AppVersion.isOlder('0.1.0-dev', '0.2.0'), isTrue);
  });

  test('versi yang tidak bisa dibaca tidak memblokir', () {
    for (final String bad in <String>['', 'abc', '1.x', '1.2.3.4', '-1']) {
      expect(AppVersion.isOlder('0.1.0', bad), isFalse, reason: bad);
      expect(AppVersion.isOlder(bad, '9.0.0'), isFalse, reason: bad);
    }
  });
}
