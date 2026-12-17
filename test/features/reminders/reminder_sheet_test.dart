import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet_labels.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

import '../../a11y/a11y_helpers.dart';
import '../tasks/task_fixtures.dart';

const DayClock _clock = DayClock(dayStartHour: 0);
final DateTime _now = DateTime(2026, 12, 15, 15, 30);

String _when(Task task) =>
    ReminderSheetLabels.when(task: task, clock: _clock, now: _now);

void main() {
  group('ReminderSheetLabels (mockup 28)', () {
    test('hari ini dengan sisa menit', () {
      expect(
        _when(makeTask(dueDate: '2026-12-15', startTime: '16:00')),
        'Hari ini 16.00 · 30 menit lagi',
      );
    });

    test('tanpa jam mulai memakai jam tenggat', () {
      expect(
        _when(makeTask(dueDate: '2026-12-15', dueTime: '18:30')),
        'Hari ini 18.30 · 3 jam lagi',
      );
    });

    test('jam sudah lewat: tanpa keterangan sisa waktu', () {
      expect(
        _when(makeTask(dueDate: '2026-12-15', dueTime: '15:00')),
        'Hari ini 15.00',
      );
    });

    test('besok pagi masih dalam 24 jam: ada sisa waktu', () {
      expect(
        _when(makeTask(dueDate: '2026-12-16', dueTime: '09:00')),
        'Besok 09.00 · 17 jam lagi',
      );
    });

    test('24 jam atau lebih, dan tanpa jam: tanpa sisa waktu', () {
      expect(
        _when(makeTask(dueDate: '2026-12-16', dueTime: '16:00')),
        'Besok 16.00',
      );
      expect(_when(makeTask(dueDate: '2026-12-15')), 'Hari ini');
    });

    test('tanpa tanggal: kosong', () {
      expect(_when(makeTask()), '');
    });
  });

  group('ReminderSheet', () {
    Future<ReminderSheetAction?> open(
      WidgetTester tester,
      Task task,
      Finder tap,
    ) async {
      ReminderSheetAction? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: RbTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => TextButton(
                onPressed: () async {
                  result = await ReminderSheet.show(
                    context,
                    task: task,
                    when: 'Hari ini 16.00 · 30 menit lagi',
                  );
                },
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      expect(find.text('Rapat Himpunan'), findsOneWidget);
      expect(find.text('Hari ini 16.00 · 30 menit lagi'), findsOneWidget);
      await tester.tap(tap);
      await tester.pumpAndSettle();
      return result;
    }

    final Task task = makeTask(title: 'Rapat Himpunan');

    testWidgets('Mulai fokus', (tester) async {
      expect(
        await open(tester, task, find.byKey(const Key('reminder_sheet_focus'))),
        ReminderSheetAction.focus,
      );
    });

    testWidgets('Selesai', (tester) async {
      expect(
        await open(tester, task, find.byKey(const Key('reminder_sheet_done'))),
        ReminderSheetAction.done,
      );
    });

    testWidgets('Tunda', (tester) async {
      expect(
        await open(
          tester,
          task,
          find.byKey(const Key('reminder_sheet_snooze')),
        ),
        ReminderSheetAction.snooze,
      );
    });

    testWidgets('Buka tugas', (tester) async {
      expect(
        await open(tester, task, find.byKey(const Key('reminder_sheet_open'))),
        ReminderSheetAction.openTask,
      );
    });

    testWidgets('tugas selesai: tanpa tombol Selesai', (tester) async {
      await open(
        tester,
        makeTask(title: 'Rapat Himpunan', status: TaskStatus.done),
        find.byKey(const Key('reminder_sheet_open')),
      );
      // Sheet sudah ditutup; buka lagi untuk memeriksa isinya.
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reminder_sheet_done')), findsNothing);
      expect(find.text(AppTexts.inboxSnooze), findsOneWidget);
    });

    testWidgets('teks 200%: target sentuh cukup besar', (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: RbTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => TextButton(
                onPressed: () => ReminderSheet.show(
                  context,
                  task: task,
                  when: 'Hari ini 16.00 · 30 menit lagi',
                ),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('buka'));
      await tester.pumpAndSettle();
      await expectAccessibleTargets(tester);
    });
  });
}
