import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/events/ui/events_screen.dart';

Widget _app(List<EventReminder> events) => ProviderScope(
  overrides: [
    clockProvider.overrideWithValue(() => DateTime(2026, 12, 23, 8)),
    eventRemindersProvider.overrideWith(
      (ref) => Stream<List<EventReminder>>.value(events),
    ),
  ],
  child: MaterialApp(theme: RbTheme.light(), home: const EventsScreen()),
);

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  testWidgets('kosong menampilkan ajakan', (tester) async {
    await tester.pumpWidget(_app(<EventReminder>[]));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.eventsEmptyTitle), findsOneWidget);
  });

  testWidgets('form baru menolak judul kosong', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(<EventReminder>[]));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event_new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event_save')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.eventTitleRequired), findsOneWidget);
    expect(find.text(AppTexts.eventTimeRequired), findsOneWidget);
  });
}
