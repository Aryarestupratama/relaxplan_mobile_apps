import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';

SplitItem _item(String date, int percent) => SplitItem(
  date: date,
  portionPercent: percent,
  minutes: 60,
  title: 'Bagian $date',
  description: '',
);

SplitPreview _preview(List<SplitItem> items) => SplitPreview.fromResult(
  SplitResult(
    method: 'even_spread',
    aiText: true,
    items: items,
    skippedDates: const <String>[],
    remainingToday: 9,
  ),
);

void main() {
  group('SplitPreview', () {
    test('fromResult: diurutkan menurut tanggal dan total 100', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-08', 33),
        _item('2026-12-06', 34),
        _item('2026-12-07', 33),
      ]);

      expect(preview.items.map((SplitItem i) => i.date), <String>[
        '2026-12-06',
        '2026-12-07',
        '2026-12-08',
      ]);
      expect(preview.totalPercent, 100);
      expect(preview.isBalanced, isTrue);
      expect(preview.difference, 0);
    });

    test('stepPortion: mengubah porsi, total tidak lagi 100', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-06', 50),
        _item('2026-12-07', 50),
      ]).stepPortion(0, 5);

      expect(preview.items[0].portionPercent, 55);
      expect(preview.totalPercent, 105);
      expect(preview.isBalanced, isFalse);
      expect(preview.difference, 5);
    });

    test('stepPortion: dibatasi 1 sampai 100', () {
      final SplitPreview low = _preview(<SplitItem>[
        _item('2026-12-06', 3),
        _item('2026-12-07', 97),
      ]).stepPortion(0, -5);
      expect(low.items[0].portionPercent, 1);
      expect(low.canStep(0, -5), isFalse);

      final SplitPreview high = _preview(<SplitItem>[
        _item('2026-12-06', 98),
        _item('2026-12-07', 2),
      ]).stepPortion(0, 5);
      expect(high.items[0].portionPercent, 100);
      expect(high.canStep(0, 5), isFalse);
    });

    test('stepPortion: indeks di luar jangkauan diabaikan', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-06', 100),
      ]);

      expect(identical(preview.stepPortion(3, 5), preview), isTrue);
      expect(preview.canStep(-1, 5), isFalse);
    });

    test('removeDay: menghapus satu hari, hari terakhir tidak bisa', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-06', 50),
        _item('2026-12-07', 50),
      ]).removeDay(0);

      expect(preview.items.single.date, '2026-12-07');
      expect(preview.totalPercent, 50);
      expect(preview.canRemoveDay, isFalse);
      expect(identical(preview.removeDay(0), preview), isTrue);
    });

    test('evenOut: sisa satu poin per hari mulai dari hari awal', () {
      final SplitPreview three = _preview(<SplitItem>[
        _item('2026-12-06', 90),
        _item('2026-12-07', 5),
        _item('2026-12-08', 5),
      ]).evenOut();
      expect(three.items.map((SplitItem i) => i.portionPercent), <int>[
        34,
        33,
        33,
      ]);
      expect(three.isBalanced, isTrue);

      final SplitPreview two = three.removeDay(0).evenOut();
      expect(two.items.map((SplitItem i) => i.portionPercent), <int>[50, 50]);
    });

    test('moveDay: tanggal bebas memindahkan dan mengurutkan ulang', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-07', 50),
        _item('2026-12-08', 50),
      ]).moveDay(0, '2026-12-10');

      expect(preview.items.map((SplitItem i) => i.date), <String>[
        '2026-12-08',
        '2026-12-10',
      ]);
      expect(preview.items[1].title, 'Bagian 2026-12-07');
      expect(preview.totalPercent, 100);
    });

    test('moveDay: tanggal yang sudah dipakai hari lain ditolak', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-07', 50),
        _item('2026-12-08', 50),
      ]);

      expect(identical(preview.moveDay(0, '2026-12-08'), preview), isTrue);
    });

    test('openDates: dalam rentang, tanpa hari dilewati dan hari terpakai', () {
      // 2026-12-06 adalah hari Minggu (ISO 7).
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-07', 34),
        _item('2026-12-08', 33),
        _item('2026-12-09', 33),
      ]);

      final Set<String> open = preview.openDates(
        index: 0,
        from: '2026-12-06',
        to: '2026-12-10',
        skipWeekdays: const <int>{7},
      );

      expect(open, <String>{'2026-12-07', '2026-12-10'});
    });

    test('openDates: tanggal hari itu sendiri selalu ikut', () {
      final SplitPreview preview = _preview(<SplitItem>[
        _item('2026-12-05', 100),
      ]);

      final Set<String> open = preview.openDates(
        index: 0,
        from: '2026-12-06',
        to: '2026-12-08',
        skipWeekdays: const <int>{},
      );

      expect(open.contains('2026-12-05'), isTrue);
      expect(open.contains('2026-12-06'), isTrue);
      expect(open.contains('2026-12-08'), isTrue);
    });
  });

  group('SplitPreview: menit mengikuti porsi (OQ-P55d)', () {
    SplitItem item(String date, int percent, int minutes) => SplitItem(
      date: date,
      portionPercent: percent,
      minutes: minutes,
      title: 'Bagian $date',
      description: '',
    );

    SplitPreview five() => SplitPreview.fromResult(
      SplitResult(
        method: 'even_spread',
        aiText: true,
        items: <SplitItem>[
          item('2026-12-03', 20, 120),
          item('2026-12-04', 20, 120),
          item('2026-12-05', 25, 150),
          item('2026-12-07', 20, 120),
          item('2026-12-08', 15, 90),
        ],
        skippedDates: const <String>['2026-12-06'],
        remainingToday: 9,
      ),
    );

    test('fromResult: total menit dari jumlah menit server', () {
      final SplitPreview preview = five();

      expect(preview.totalMinutes, 600);
      expect(preview.items.map((SplitItem i) => i.minutes), <int>[
        120,
        120,
        150,
        120,
        90,
      ]);
    });

    test('stepPortion: menit hari itu ikut, hari lain tetap', () {
      final SplitPreview preview = five().stepPortion(2, 5);

      expect(preview.items[2].portionPercent, 30);
      expect(preview.items[2].minutes, 180);
      expect(preview.items[0].minutes, 120);
      expect(preview.totalMinutes, 600);
    });

    test('stepPortion: paling sedikit 1 menit', () {
      final SplitPreview tiny = SplitPreview.fromResult(
        SplitResult(
          method: 'even_spread',
          aiText: true,
          items: <SplitItem>[
            item('2026-12-06', 99, 29),
            item('2026-12-07', 1, 1),
          ],
          skippedDates: const <String>[],
          remainingToday: 1,
        ),
      );

      expect(tiny.totalMinutes, 30);
      // 1% dari 30 menit dibulatkan ke 0, ditahan di 1.
      expect(tiny.stepPortion(1, -5).items[1].minutes, 1);
    });

    test('evenOut: menit ikut porsi baru', () {
      final SplitPreview even = five().evenOut();

      expect(even.items.map((SplitItem i) => i.portionPercent), <int>[
        20,
        20,
        20,
        20,
        20,
      ]);
      expect(even.items.map((SplitItem i) => i.minutes), <int>[
        120,
        120,
        120,
        120,
        120,
      ]);
    });

    test(
      'removeDay dan moveDay: total menit tetap, menit hari tidak berubah',
      () {
        final SplitPreview removed = five().removeDay(0);
        expect(removed.totalMinutes, 600);
        expect(removed.items.first.minutes, 120);

        final SplitPreview moved = five().moveDay(0, '2026-12-09');
        expect(moved.items.last.date, '2026-12-09');
        expect(moved.items.last.minutes, 120);
      },
    );

    group('jam per bagian', () {
      SplitItem timed(String date) => SplitItem(
        date: date,
        portionPercent: 50,
        minutes: 120,
        title: 'Bagian $date',
        description: '',
        startTime: '08:00',
        endTime: '10:00',
      );

      test('setStart: lama blok tetap, jam selesai ikut bergeser', () {
        final SplitPreview preview = _preview(<SplitItem>[
          timed('2026-12-06'),
          timed('2026-12-07'),
        ]).setStart(0, '09:30');

        expect(preview.items[0].startTime, '09:30');
        expect(preview.items[0].endTime, '11:30');
        expect(preview.items[0].minutes, 120);
        expect(preview.items[1].startTime, '08:00');
      });

      test('setStart: dibatasi 23.59; bila tak tersisa, tidak berubah', () {
        final SplitPreview preview = _preview(<SplitItem>[
          timed('2026-12-06'),
          timed('2026-12-07'),
        ]);

        expect(preview.setStart(0, '22:30').items[0].endTime, '23:59');
        expect(preview.setStart(0, '23:59'), same(preview));
      });

      test('setEnd: harus setelah jam mulai', () {
        final SplitPreview preview = _preview(<SplitItem>[
          timed('2026-12-06'),
          timed('2026-12-07'),
        ]);

        expect(preview.setEnd(0, '11:15').items[0].endTime, '11:15');
        expect(preview.setEnd(0, '08:00'), same(preview));
        expect(preview.setEnd(0, '07:00'), same(preview));
        expect(preview.setEnd(5, '11:00'), same(preview));
      });

      test('tanpa jam: setStart dan setEnd tidak mengubah apa pun', () {
        final SplitPreview preview = _preview(<SplitItem>[
          _item('2026-12-06', 50),
          _item('2026-12-07', 50),
        ]);

        expect(preview.setStart(0, '09:00'), same(preview));
        expect(preview.setEnd(0, '10:00'), same(preview));
      });
    });
  });
}
