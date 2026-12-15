import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/inbox/data/inbox_group.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  final DateTime now = DateTime(2026, 12, 13, 12);
  const DayClock clock = DayClock(dayStartHour: 4);

  group('timeLabel', () {
    test('hari ini: relatif', () {
      expect(InboxLabels.timeLabel(now, now, clock), 'Baru saja');
      expect(
        InboxLabels.timeLabel(DateTime(2026, 12, 13, 11, 48), now, clock),
        '12 menit lalu',
      );
      expect(
        InboxLabels.timeLabel(DateTime(2026, 12, 13, 9, 30), now, clock),
        '2 jam lalu',
      );
    });

    test('kemarin: kata Kemarin dan jam', () {
      expect(
        InboxLabels.timeLabel(DateTime(2026, 12, 12, 21), now, clock),
        'Kemarin 21.00',
      );
    });

    test('lebih lama: tanggal pendek dan jam', () {
      expect(
        InboxLabels.timeLabel(DateTime(2026, 12, 6, 9), now, clock),
        '6 Des, 09.00',
      );
    });

    test('pukul 01.00 dihitung hari sebelumnya', () {
      expect(
        InboxLabels.timeLabel(DateTime(2026, 12, 13, 1), now, clock),
        'Kemarin 01.00',
      );
    });
  });

  group('groupTitle', () {
    InboxGroup group(int daysAgo, DateTime date) =>
        InboxGroup(daysAgo: daysAgo, date: date, items: const []);

    test('Hari ini, Kemarin, dan tanggal', () {
      expect(
        InboxLabels.groupTitle(group(0, DateTime(2026, 12, 13))),
        'Hari ini',
      );
      expect(
        InboxLabels.groupTitle(group(1, DateTime(2026, 12, 12))),
        'Kemarin',
      );
      expect(
        InboxLabels.groupTitle(group(7, DateTime(2026, 12, 6))),
        '6 Desember',
      );
    });
  });
}
