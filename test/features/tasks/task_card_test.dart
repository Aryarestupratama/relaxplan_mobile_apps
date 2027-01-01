import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';

import 'task_fixtures.dart';

Widget _wrap(
  Task task, {
  Category? category,
  VoidCallback? onToggle,
  VoidCallback? onOpen,
  VoidCallback? onReschedule,
  SubtaskProgress? progress,
  bool todayContext = false,
}) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(
      body: SingleChildScrollView(
        child: TaskCard(
          task: task,
          category: category,
          clock: const DayClock(dayStartHour: 4),
          now: DateTime(2026, 12, 6, 10),
          onToggleDone: onToggle ?? () {},
          onOpen: onOpen ?? () {},
          onReschedule: onReschedule ?? () {},
          subtaskProgress: progress,
          todayContext: todayContext,
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('menampilkan judul, kategori, prioritas, tenggat, estimasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        makeTask(
          title: 'Laporan praktikum',
          categoryId: 'c1',
          priority: TaskPriority.high,
          dueDate: '2026-12-07',
          dueTime: '16:00',
          estimateMinutes: 90,
        ),
        category: makeCategory(),
      ),
    );

    expect(find.text('Laporan praktikum'), findsOneWidget);
    expect(find.text('Kuliah'), findsOneWidget);
    expect(find.text('Tinggi'), findsOneWidget);
    expect(find.text('Besok, 16.00'), findsOneWidget);
    expect(find.text('1 jam 30 mnt'), findsOneWidget);
    expect(find.text('Geser jadwal?'), findsNothing);
  });

  testWidgets('tanpa kategori menampilkan "Tanpa kategori"', (tester) async {
    await tester.pumpWidget(_wrap(makeTask()));
    expect(find.text('Tanpa kategori'), findsOneWidget);
  });

  testWidgets('terlambat: teks, ikon, dan tautan Geser jadwal', (tester) async {
    int reschedules = 0;
    await tester.pumpWidget(
      _wrap(makeTask(dueDate: '2026-12-05'), onReschedule: () => reschedules++),
    );

    expect(find.textContaining('Terlambat 1 hari'), findsOneWidget);
    await tester.tap(find.text('Geser jadwal?'));
    expect(reschedules, 1);
  });

  testWidgets('konteks hari ini: tenggat hari ini tanpa awalan, jam saja', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        makeTask(dueDate: '2026-12-06', dueTime: '16:00'),
        todayContext: true,
      ),
    );
    expect(find.text('16.00'), findsOneWidget);
    expect(find.text('Hari ini, 16.00'), findsNothing);

    await tester.pumpWidget(
      _wrap(makeTask(dueDate: '2026-12-06'), todayContext: true),
    );
    expect(find.text('Hari ini'), findsOneWidget);
  });

  testWidgets('tanpa konteks hari ini tenggat tetap lengkap dengan hari', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(makeTask(dueDate: '2026-12-06', dueTime: '16:00')),
    );
    expect(find.text('Hari ini, 16.00'), findsOneWidget);
  });

  testWidgets('konteks hari ini: terlambat tanpa tanggal, tautan tetap', (
    tester,
  ) async {
    int reschedules = 0;
    await tester.pumpWidget(
      _wrap(
        makeTask(dueDate: '2026-12-05'),
        todayContext: true,
        onReschedule: () => reschedules++,
      ),
    );
    expect(find.text('Terlambat 1 hari'), findsOneWidget);
    await tester.tap(find.text('Geser jadwal?'));
    expect(reschedules, 1);
  });

  testWidgets('terlambat tanpa konteks hari ini memuat tanggal tenggat', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(makeTask(dueDate: '2026-12-05')));
    expect(find.textContaining('Terlambat 1 hari ·'), findsOneWidget);
  });

  testWidgets('tugas selesai tidak ditandai terlambat dan judulnya dicoret', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        makeTask(
          title: 'Selesai',
          status: TaskStatus.done,
          dueDate: '2026-12-05',
        ),
      ),
    );

    expect(find.textContaining('Terlambat'), findsNothing);
    final Text title = tester.widget<Text>(find.text('Selesai'));
    expect(title.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('kotak centang dan kartu memanggil aksinya masing-masing', (
    tester,
  ) async {
    int toggles = 0;
    int opens = 0;
    await tester.pumpWidget(
      _wrap(
        makeTask(title: 'Judul'),
        onToggle: () => toggles++,
        onOpen: () => opens++,
      ),
    );

    await tester.tap(find.byType(TaskCheckbox));
    // Perubahan disimpan setelah animasi centang.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(toggles, 1);
    expect(opens, 0);

    await tester.tap(find.text('Judul'));
    expect(opens, 1);
  });

  testWidgets('kotak centang punya label pembaca layar', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(makeTask(title: 'Judul')));
    expect(find.bySemanticsLabel('Tandai selesai: Judul'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('menampilkan hitungan dan bilah progres subtugas', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(makeTask(), progress: const SubtaskProgress(done: 2, total: 5)),
    );

    expect(find.text('2/5 subtugas'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    final LinearProgressIndicator bar = tester.widget(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.4);
    expect(
      find.bySemanticsLabel('Kemajuan subtugas: 2 dari 5 selesai'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tanpa subtugas tidak ada hitungan dan bilah progres', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(makeTask()));

    expect(find.textContaining('subtugas'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('tugas hasil AI berlabel Dari AI, tugas manual tidak', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(makeTask(source: 'ai')));
    expect(find.text('Dari AI'), findsOneWidget);

    await tester.pumpWidget(_wrap(makeTask()));
    expect(find.text('Dari AI'), findsNothing);
  });
}
