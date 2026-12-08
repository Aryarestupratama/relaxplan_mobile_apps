import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/sync/sync_batcher.dart';
import 'package:relaxplan/core/sync/sync_timestamps.dart';

void main() {
  group('SyncBatcher.takeCount', () {
    test('kosong menghasilkan 0', () {
      expect(SyncBatcher.takeCount(<int>[], maxCount: 100, maxBytes: 10), 0);
    });

    test('dibatasi jumlah', () {
      expect(
        SyncBatcher.takeCount(
          List<int>.filled(5, 1),
          maxCount: 3,
          maxBytes: 1000,
        ),
        3,
      );
    });

    test('dibatasi ukuran total', () {
      expect(
        SyncBatcher.takeCount(<int>[40, 40, 40], maxCount: 100, maxBytes: 100),
        2,
      );
    });

    test('mutasi besar tetap dikirim sendirian', () {
      expect(
        SyncBatcher.takeCount(<int>[500, 10], maxCount: 100, maxBytes: 100),
        1,
      );
    });
  });

  group('SyncTimestamps.incomingWins', () {
    test('lokal kosong: server menang', () {
      expect(
        SyncTimestamps.incomingWins(
          local: null,
          incoming: '2026-12-06T09:00:00.000000Z',
        ),
        isTrue,
      );
    });

    test('sama atau lebih baru menang, lebih lama kalah', () {
      const String local = '2026-12-06T09:00:00.500Z';
      expect(
        SyncTimestamps.incomingWins(
          local: local,
          incoming: '2026-12-06T09:00:00.500000Z',
        ),
        isTrue,
      );
      expect(
        SyncTimestamps.incomingWins(
          local: local,
          incoming: '2026-12-06T09:00:01.000000Z',
        ),
        isTrue,
      );
      expect(
        SyncTimestamps.incomingWins(
          local: local,
          incoming: '2026-12-06T09:00:00.400000Z',
        ),
        isFalse,
      );
    });

    test('teks tak terbaca: server menang', () {
      expect(
        SyncTimestamps.incomingWins(
          local: 'rusak',
          incoming: '2026-12-06T09:00:00.000000Z',
        ),
        isTrue,
      );
    });
  });
}
