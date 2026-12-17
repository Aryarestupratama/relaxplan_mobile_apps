import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/features/inbox/data/inbox_group.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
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
