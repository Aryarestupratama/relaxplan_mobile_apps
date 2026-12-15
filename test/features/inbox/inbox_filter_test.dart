import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/inbox/data/inbox_filter.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';

InboxItem _item(String id, String kind) {
  return InboxItem(
    id: id,
    reminderKey: 'k-$id',
    kind: kind,
    title: 'Judul $id',
    body: 'Isi $id',
    payload: 'task:t1',
    firedAt: DateTime(2026, 12, 13, 9),
    isRead: false,
  );
}

void main() {
  final List<InboxItem> items = <InboxItem>[
    _item('d', 'deadline'),
    _item('s', 'sleep'),
    _item('a', 'sleep_affirmation'),
    _item('f', 'focus'),
    _item('x', 'tidak_dikenal'),
  ];

  List<String> ids(InboxFilter filter) =>
      filter.apply(items).map((InboxItem i) => i.id).toList();

  test('Semua meloloskan semua saluran, urutan tetap', () {
    expect(ids(InboxFilter.all), <String>['d', 's', 'a', 'f', 'x']);
  });

  test('Tugas hanya pengingat tenggat', () {
    expect(ids(InboxFilter.tasks), <String>['d']);
  });

  test('Istirahat: pengingat tidur dan pesan tengah tidur', () {
    expect(ids(InboxFilter.rest), <String>['s', 'a']);
  });
}
