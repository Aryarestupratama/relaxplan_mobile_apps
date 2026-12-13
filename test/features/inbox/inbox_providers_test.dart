import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';

InboxItem _item(String id, DateTime firedAt, {bool isRead = false}) {
  return InboxItem(
    id: id,
    reminderKey: 'k-$id',
    kind: 'deadline',
    title: 'Judul',
    body: 'Isi',
    payload: 'task:t1',
    firedAt: firedAt,
    isRead: isRead,
  );
}

void main() {
  test('daftar hanya memuat yang sudah waktunya dan lencana menghitung belum dibaca', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 13, 12)),
        inboxRowsProvider.overrideWith(
          (ref) => Stream<List<InboxItem>>.value(<InboxItem>[
            _item('lama', DateTime(2026, 12, 13, 9)),
            _item('baca', DateTime(2026, 12, 13, 10), isRead: true),
            _item('nanti', DateTime(2026, 12, 13, 18)),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);

    // Riverpod 3 menjeda provider tanpa pendengar, jadi didengarkan dulu.
    final ProviderSubscription<AsyncValue<List<InboxItem>>> sub = container
        .listen(inboxItemsProvider, (previous, next) {});
    addTearDown(sub.close);
    for (int i = 0; i < 10 && !sub.read().hasValue; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    final List<InboxItem> items = container.read(inboxItemsProvider).value!;
    expect(items.map((InboxItem i) => i.id).toList(), <String>['baca', 'lama']);
    expect(container.read(inboxUnreadCountProvider), 1);
  });

  test('sebelum data siap, lencana nol', () {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 13, 12)),
        inboxRowsProvider.overrideWith(
          (ref) => const Stream<List<InboxItem>>.empty(),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(inboxUnreadCountProvider), 0);
  });
}
