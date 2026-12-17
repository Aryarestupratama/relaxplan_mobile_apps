import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_detail_screen.dart';

const String _stamp = '2026-12-15T01:00:00.000Z';

/// Membongkar pohon widget lalu memberi waktu pada timer penutup stream drift
/// (Timer 0 detik), supaya tidak ada timer tertunda di akhir tes.
Future<void> _teardownTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('id'));
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> insertNote({String? taskId}) {
    return db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            id: 'n1',
            noteDate: '2026-12-15',
            topic: 'Hukum I Termodinamika',
            createdAt: _stamp,
            updatedAt: _stamp,
            taskId: Value(taskId),
            body: const Value('Perubahan energi dalam sama dengan Q.'),
          ),
        );
  }

  Future<void> insertTaskWithSubtasks() async {
    await db
        .into(db.tasks)
        .insert(
          TasksCompanion.insert(
            id: 't1',
            title: 'Olah data praktikum',
            createdAt: _stamp,
            updatedAt: _stamp,
          ),
        );
    for (int i = 1; i <= 5; i++) {
      await db
          .into(db.subtasks)
          .insert(
            SubtasksCompanion.insert(
              id: 's$i',
              taskId: 't1',
              title: 'Langkah $i',
              createdAt: _stamp,
              updatedAt: _stamp,
              done: Value(i <= 2),
            ),
          );
    }
  }

  Widget app(String id, {Map<String, int> focus = const <String, int>{}}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 15, 9)),
        categoryMapProvider.overrideWithValue(const <String, Category>{}),
        noteFocusSecondsProvider.overrideWith(
          (ref) => Stream<Map<String, int>>.value(focus),
        ),
      ],
      child: MaterialApp(
        theme: RbTheme.light(),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const <Locale>[Locale('id')],
        home: NoteDetailScreen(noteId: id),
      ),
    );
  }

  testWidgets('menampilkan topik, tanggal, menit fokus, tugas, dan isi', (
    tester,
  ) async {
    await insertTaskWithSubtasks();
    await insertNote(taskId: 't1');
    await tester.pumpWidget(
      app('n1', focus: const <String, int>{'t1|2026-12-15': 1500}),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hukum I Termodinamika'), findsOneWidget);
    expect(
      find.text('Selasa, 15 Desember 2026 · ${AppTexts.noteFocusMinutes(25)}'),
      findsOneWidget,
    );
    expect(find.text('Olah data praktikum'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.byKey(const Key('note_detail_body')), findsOneWidget);
    expect(find.text(AppTexts.noteDetailEncourage), findsOneWidget);
    expect(find.byKey(const Key('note_detail_focus_button')), findsOneWidget);
    await _teardownTree(tester);
  });

  testWidgets('tanpa tugas: tanpa kartu tugas dan tanpa Mulai fokus', (
    tester,
  ) async {
    await insertNote();
    await tester.pumpWidget(app('n1'));
    await tester.pumpAndSettle();
    expect(find.text('Selasa, 15 Desember 2026'), findsOneWidget);
    expect(find.byKey(const Key('note_detail_task_card')), findsNothing);
    expect(find.byKey(const Key('note_detail_focus_button')), findsNothing);
    await _teardownTree(tester);
  });

  testWidgets('catatan tidak ada menampilkan keadaan kosong', (tester) async {
    await tester.pumpWidget(app('tidak-ada'));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.noteNotFoundTitle), findsOneWidget);
    await _teardownTree(tester);
  });
}
