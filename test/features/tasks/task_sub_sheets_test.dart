import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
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
    expect(find.text('3 subtugas'), findsOneWidget);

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

  testWidgets('Catatan: isi awal tampil dan hasil dikembalikan', (
    tester,
  ) async {
    String? result;
    await _pump(
      tester,
      (context) => TextButton(
        onPressed: () async =>
            result = await showTaskNoteSheet(context, initial: 'Awal'),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('Awal'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('task_note_field')),
      'Butuh data praktikum',
    );
    await tester.tap(find.byKey(const Key('task_note_done')));
    await tester.pumpAndSettle();
    expect(result, 'Butuh data praktikum');
  });
}
