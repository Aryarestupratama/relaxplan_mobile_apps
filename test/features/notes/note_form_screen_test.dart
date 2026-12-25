import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_form_screen.dart';

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('id'));
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Widget app({String? noteId, bool missing = false}) {
    final GoRouter router = GoRouter(
      initialLocation: '/start',
      routes: <RouteBase>[
        GoRoute(
          path: '/start',
          builder: (context, state) => const Scaffold(body: Text('daftar')),
        ),
        GoRoute(
          path: '/form',
          builder: (context, state) => NoteFormScreen(noteId: noteId),
        ),
      ],
    );
    addTearDown(router.dispose);
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        noteTodayProvider.overrideWithValue('2026-12-14'),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 14, 9)),
        if (missing)
          noteByIdProvider.overrideWith((ref, id) => Stream<Note?>.value(null)),
        categoriesProvider.overrideWith(
          (ref) => Stream<List<Category>>.value(const <Category>[]),
        ),
      ],
      child: MaterialApp.router(
        theme: RbTheme.light(),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const <Locale>[Locale('id')],
        routerConfig: router,
      ),
    );
  }

  Future<void> open(
    WidgetTester tester, {
    String? noteId,
    bool missing = false,
  }) async {
    // Layar tinggi: isi formulir di bawah tidak dibangun di layar bawaan.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(noteId: noteId, missing: missing));
    await tester.pumpAndSettle();
    unawaited(GoRouter.of(tester.element(find.text('daftar'))).push('/form'));
    await tester.pumpAndSettle();
  }

  testWidgets('topik kosong menampilkan galat dan tidak menyimpan', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(AppTexts.noteNewTitle), findsOneWidget);
    await _tapVisible(tester, find.byKey(const Key('note_save_button')));
    expect(find.text(AppTexts.noteTopicRequired), findsOneWidget);
    expect(await db.select(db.notes).get(), isEmpty);
  });

  testWidgets('simpan membuat catatan dan menutup layar', (tester) async {
    await open(tester);
    await tester.enterText(
      find.byKey(const Key('note_topic_field')),
      'Hukum I Termodinamika',
    );
    await tester.enterText(
      find.byKey(const Key('note_body_field')),
      'Energi kekal.',
    );
    await _tapVisible(tester, find.byKey(const Key('note_understanding_2')));
    await _tapVisible(tester, find.byKey(const Key('note_save_button')));
    final List<Note> rows = await db.select(db.notes).get();
    expect(rows, hasLength(1));
    expect(rows.single.topic, 'Hukum I Termodinamika');
    expect(rows.single.noteDate, '2026-12-14');
    expect(rows.single.understanding, 2);
    expect(find.text('daftar'), findsOneWidget);
  });

  testWidgets('tata letak mengikuti mockup 33', (tester) async {
    await open(tester);
    expect(find.text(AppTexts.noteLinkLabel), findsOneWidget);
    expect(find.text(AppTexts.noteUnderstanding1), findsOneWidget);
    expect(find.text(AppTexts.noteUnderstanding2), findsOneWidget);
    expect(find.text(AppTexts.noteUnderstanding3), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('note_attachments_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(AppTexts.noteAttachmentsAdd), findsOneWidget);
  });

  testWidgets('pilihan paham dapat dikosongkan dengan ketuk ulang', (
    tester,
  ) async {
    await open(tester);
    await _tapVisible(tester, find.byKey(const Key('note_understanding_3')));
    await _tapVisible(tester, find.byKey(const Key('note_understanding_3')));
    await tester.enterText(find.byKey(const Key('note_topic_field')), 'T');
    await _tapVisible(tester, find.byKey(const Key('note_save_button')));
    expect((await db.select(db.notes).get()).single.understanding, isNull);
  });

  testWidgets('ubah catatan mengisi formulir dan menyimpan perubahan', (
    tester,
  ) async {
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            id: 'n-1',
            noteDate: '2026-12-03',
            topic: 'Lama',
            createdAt: '2026-12-03T01:00:00Z',
            updatedAt: '2026-12-03T01:00:00Z',
          ),
        );
    await open(tester, noteId: 'n-1');
    expect(find.text(AppTexts.noteEditTitle), findsOneWidget);
    expect(find.text('Lama'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('note_topic_field')), 'Baru');
    await _tapVisible(tester, find.byKey(const Key('note_save_button')));
    final Note row = (await db.select(db.notes).get()).single;
    expect(row.topic, 'Baru');
    expect(row.noteDate, '2026-12-03');
  });

  testWidgets('catatan tidak ada menampilkan keadaan kosong', (tester) async {
    await open(tester, noteId: 'tidak-ada', missing: true);
    expect(find.text(AppTexts.noteNotFoundTitle), findsOneWidget);
  });
}
