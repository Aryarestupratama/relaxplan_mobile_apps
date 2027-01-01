import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_conflicts.dart';
import 'package:relaxplan/features/planner/ui/day_plan_card.dart';

const SplitItem _timed = SplitItem(
  date: '2026-12-15',
  portionPercent: 20,
  minutes: 120,
  title: 'Kerangka laporan',
  description: 'Siapkan kerangka.',
  startTime: '08:00',
  endTime: '10:00',
);

Future<void> _pump(
  WidgetTester tester, {
  SplitItem item = _timed,
  bool isDeadline = false,
  List<int> reminders = const <int>[],
  SplitConflict? conflict,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: RbTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: DayPlanCard(
            index: 0,
            item: item,
            now: DateTime(2026, 12, 10),
            onEdit: () {},
            isDeadline: isDeadline,
            reminderOffsets: reminders,
            conflict: conflict,
          ),
        ),
      ),
    ),
  );
}

Future<void> _pumpSheet(
  WidgetTester tester, {
  SplitItem item = _timed,
  SplitConflict? conflict,
  ValueChanged<String>? onStart,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: RbTheme.light(),
      home: Scaffold(
        body: DayPlanSheet(
          index: 0,
          item: item,
          now: DateTime(2026, 12, 10),
          canStepUp: true,
          canStepDown: true,
          canRemove: true,
          onStep: (_) {},
          onMove: () {},
          onRemove: () {},
          onStart: onStart ?? (_) {},
          onEnd: (_) {},
          onClose: () {},
          conflict: conflict,
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('baris: jam, judul, porsi, pengingat', (tester) async {
    await _pump(tester, reminders: <int>[30]);

    expect(find.text('Sel, 15 Des, 08.00 - 10.00'), findsOneWidget);
    expect(find.text('Kerangka laporan'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('30 menit sebelum'), findsOneWidget);
    expect(find.byKey(const Key('split_panel_0')), findsNothing);
  });

  testWidgets('pengingat ganda urut kecil ke besar, dipisah koma', (
    tester,
  ) async {
    await _pump(tester, reminders: <int>[30, 60]);

    expect(find.text('30 menit sebelum, 1 jam sebelum'), findsOneWidget);
  });

  testWidgets('tanpa jam: tanpa pengingat meski dipilih', (tester) async {
    await _pump(
      tester,
      item: const SplitItem(
        date: '2026-12-15',
        portionPercent: 20,
        minutes: 120,
        title: 'Tanpa jam',
        description: '',
      ),
      reminders: <int>[30],
    );

    expect(find.text('Sel, 15 Des, ± 2 jam'), findsOneWidget);
    expect(find.byKey(const Key('split_reminder_0')), findsNothing);
  });

  testWidgets('hari tenggat: chip Tenggat di atas tanggal', (tester) async {
    await _pump(tester, isDeadline: true);

    expect(find.text('Tenggat'), findsOneWidget);
    expect(find.text('Sel, 15 Des, 08.00 - 10.00'), findsOneWidget);
  });

  testWidgets('bentrok: kotak peach di baris dan di lembar', (tester) async {
    const SplitConflict clash = SplitConflict(
      title: 'Rapat Himpunan',
      startTime: '16:00',
    );
    await _pump(tester, conflict: clash);
    expect(find.text('Bentrok dengan Rapat Himpunan 16.00.'), findsOneWidget);

    await _pumpSheet(tester, conflict: clash);
    expect(find.byKey(const Key('split_conflict_0')), findsOneWidget);
  });

  testWidgets('lembar: jam, porsi, pindah hari, hapus, selesai', (
    tester,
  ) async {
    await _pumpSheet(tester);

    expect(find.text('Siapkan kerangka.'), findsOneWidget);
    expect(find.text('08.00'), findsOneWidget);
    expect(find.text('10.00'), findsOneWidget);
    expect(find.text('Porsi'), findsOneWidget);
    expect(find.text('Pindah hari'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.byKey(const Key('split_step_up_0')), findsOneWidget);
    expect(find.byKey(const Key('split_remove_0')), findsOneWidget);
  });

  testWidgets('lembar tanpa jam: tanpa kolom jam', (tester) async {
    await _pumpSheet(
      tester,
      item: const SplitItem(
        date: '2026-12-15',
        portionPercent: 20,
        minutes: 120,
        title: 'Tanpa jam',
        description: '',
      ),
    );

    expect(find.byKey(const Key('split_start_0')), findsNothing);
    expect(find.byKey(const Key('split_end_0')), findsNothing);
    expect(find.byKey(const Key('split_move_0')), findsOneWidget);
  });

  testWidgets('ketuk jam mulai: pemilih jam mengirim HH:mm', (tester) async {
    String? picked;
    await _pumpSheet(tester, onStart: (String v) => picked = v);

    await tester.tap(find.byKey(const Key('split_start_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(picked, '08:00');
  });
}
