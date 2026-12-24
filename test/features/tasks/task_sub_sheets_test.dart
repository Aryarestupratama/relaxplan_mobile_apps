import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_estimate_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_note_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_subtasks_sheet.dart';

Future<void> _pump(WidgetTester tester, Widget Function(BuildContext) body) {
  return tester.pumpWidget(
    MaterialApp(
      theme: RbTheme.light(),
      home: Builder(builder: (context) => Scaffold(body: body(context))),
    ),
  );
}

void main() {
  testWidgets('Estimasi: stepper bergeser 30 menit dan batas bawah', (
    tester,
  ) async {
    TaskEstimateResult? result;
    await _pump(
      tester,
      (context) => TextButton(
        onPressed: () async =>
            result = await showTaskEstimateSheet(context, initialMinutes: 120),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    // "2 jam" juga ada pada pilihan cepat, jadi nilai stepper dibaca lewat key.
    void expectValue(String value) {
      final Text shown = tester.widget<Text>(
        find.byKey(const Key('task_estimate_value')),
      );
      expect(shown.data, value);
    }

    expectValue('2 jam');

    await tester.tap(find.byKey(const Key('task_estimate_more')));
    await tester.pumpAndSettle();
    expectValue('2 jam 30 mnt');

    await tester.tap(find.byKey(const Key('task_estimate_less')));
    await tester.tap(find.byKey(const Key('task_estimate_less')));
    await tester.pumpAndSettle();
    expectValue('1 jam 30 mnt');

    await tester.tap(find.byKey(const Key('task_estimate_done')));
    await tester.pumpAndSettle();
    expect(result?.minutes, 90);
  });

  testWidgets('Estimasi: sesi Pomodoro mengikuti lama fokus', (tester) async {
    await _pump(
      tester,
      (context) => TextButton(
        onPressed: () => showTaskEstimateSheet(
          context,
          initialMinutes: 120,
          focusMinutes: 50,
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('sekitar 3 sesi Pomodoro'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task_estimate_quick_120')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task_estimate_pomodoro')), findsNothing);
  });

  testWidgets('Estimasi: keterangan Bagi dengan AI tampil', (
    tester,
  ) async {
    await _pump(
      tester,
      (context) => TextButton(
        onPressed: () => showTaskEstimateSheet(context, initialMinutes: null),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('task_estimate_ai_card'), skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text(AppTexts.estimateAiNote), findsOneWidget);
  });

  testWidgets('Estimasi: mengetuk pilihan aktif melepas estimasi', (
    tester,
  ) async {
    TaskEstimateResult? result;
    await _pump(
      tester,
      (context) => TextButton(
        onPressed: () async =>
            result = await showTaskEstimateSheet(context, initialMinutes: 60),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task_estimate_quick_60')));
    await tester.pumpAndSettle();
    expect(find.text('Belum diatur'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task_estimate_done')));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result?.minutes, isNull);
  });

  testWidgets('Subtugas: urutan bisa diseret', (tester) async {
    List<String>? result;
    await _pump(
      tester,
      (context) => TextButton(
        onPressed: () async => result = await showTaskSubtasksSheet(
          context,
          initial: const <String>['Satu', 'Dua', 'Tiga'],
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task_subtask_item_2')), findsOneWidget);

    await tester.drag(
      find.byIcon(RbIcons.dragHandle).first,
      const Offset(0, 120),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task_subtasks_done')));
    await tester.pumpAndSettle();
    expect(result, isNotNull);
    expect(result!.first, isNot('Satu'));
    expect(result, unorderedEquals(<String>['Satu', 'Dua', 'Tiga']));
  });

  testWidgets('Catatan: memindahkan catatan perlu konfirmasi', (tester) async {
    await initializeDateFormatting('id');
    TaskNoteResult? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notesProvider.overrideWith(
            (ref) => Stream<List<Note>>.value(const <Note>[
              Note(
                id: 'n1',
                taskId: 'lain',
                noteDate: '2026-12-03',
                topic: 'Termodinamika',
                isPinned: false,
                createdAt: '2026-12-03T00:00:00.000Z',
                updatedAt: '2026-12-03T00:00:00.000Z',
                isDeleted: false,
              ),
            ]),
          ),
          tasksProvider.overrideWith((ref) => Stream.value(const <Task>[])),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(const <Category>[]),
          ),
          noteTodayProvider.overrideWithValue('2026-12-03'),
        ],
        child: MaterialApp(
          theme: RbTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await showTaskNoteSheet(
                  context,
                  initial: '',
                  taskId: 'ini',
                ),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task_note_link_notes')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task_note_link_n1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pindahkan'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task_note_links_done')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task_note_done')));
    await tester.pumpAndSettle();
    expect(result?.noteLinks, <String, bool>{'n1': true});
  });

  testWidgets('Catatan: isi awal tampil dan hasil dikembalikan', (
    tester,
  ) async {
    TaskNoteResult? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notesProvider.overrideWith((ref) => Stream.value(const <Note>[])),
        ],
        child: MaterialApp(
          theme: RbTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => result = await showTaskNoteSheet(
                  context,
                  initial: 'Awal',
                ),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('Awal'), findsOneWidget);

    expect(find.text('4/2.000'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('task_note_field')),
      'Butuh data praktikum',
    );
    await tester.tap(find.byKey(const Key('task_note_done')));
    await tester.pumpAndSettle();
    expect(result?.text, 'Butuh data praktikum');
    expect(result?.noteLinks, isEmpty);
  });
}
