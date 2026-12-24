import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_search_screen.dart';
import 'package:relaxplan/features/notes/ui/notes_screen.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Note _note(String id, String date, {bool pinned = false}) => Note(
  id: id,
  noteDate: date,
  topic: 'Topik $id',
  isPinned: pinned,
  createdAt: '2026-12-14T01:00:00Z',
  updatedAt: '2026-12-14T01:00:00Z',
  isDeleted: false,
);

Widget _app(List<Note> notes, {SharedPreferences? prefs}) => ProviderScope(
  overrides: [
    if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
    notesProvider.overrideWith((ref) => Stream<List<Note>>.value(notes)),
    tasksProvider.overrideWith((ref) => Stream<List<Task>>.value(<Task>[])),
    categoryMapProvider.overrideWithValue(const <String, Category>{}),
    noteTodayProvider.overrideWithValue('2026-12-14'),
    searchAttachmentsProvider.overrideWith(
      (ref) => Stream<List<Attachment>>.value(const <Attachment>[]),
    ),
    noteFocusSecondsProvider.overrideWith(
      (ref) => Stream<Map<String, int>>.value(const <String, int>{}),
    ),
  ],
  child: MaterialApp(
    theme: RbTheme.light(),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const <Locale>[Locale('id')],
    home: prefs == null ? const NotesScreen() : const NoteSearchScreen(),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  testWidgets('daftar kosong', (tester) async {
    await tester.pumpWidget(_app(<Note>[]));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.noteEmptyTitle), findsOneWidget);
  });

  testWidgets('disematkan tampil di atas', (tester) async {
    await tester.pumpWidget(
      _app(<Note>[
        _note('a', '2026-12-14'),
        _note('b', '2026-12-12', pinned: true),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.notePinned), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Topik b')).dy,
      lessThan(tester.getTopLeft(find.text('Topik a')).dy),
    );
  });

  testWidgets('pencarian catatan menyaring', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _app(<Note>[
        _note('a', '2026-12-14'),
        _note('b', '2026-12-12'),
      ], prefs: prefs),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('search_field')), 'topik a');
    await tester.pumpAndSettle();
    expect(find.text('Topik b'), findsNothing);
    expect(find.text('Topik a'), findsOneWidget);
  });
}
