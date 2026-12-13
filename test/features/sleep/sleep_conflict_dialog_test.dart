import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/sleep/ui/sleep_conflict_dialog.dart';

/// Hasil dialog yang sedang dibuka oleh [_open].
late Future<SleepChoice?> _result;

Future<void> _open(
  WidgetTester tester, {
  String? shiftedStart = '05:00',
  bool morning = true,
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    MaterialApp(
      theme: RbTheme.light(),
      home: Builder(
        builder: (BuildContext c) {
          context = c;
          return const Scaffold();
        },
      ),
    ),
  );
  _result = showSleepConflictDialog(
    context,
    shiftedStart: shiftedStart,
    shiftedIsMorning: morning,
  );
  await tester.pumpAndSettle();
}

Future<SleepChoice?> _choose(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  return _result;
}

void main() {
  testWidgets('memuat judul, saran, dan catatan gaya hidup', (tester) async {
    await _open(tester);
    expect(find.text(AppTexts.sleepConflictTitle), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictBody), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictDecision), findsOneWidget);
    // RULE-P046: layar yang menyentuh tidur memuat catatan gaya hidup.
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
  });

  testWidgets('tiga pilihan tampil; geser menyebut jam bangun', (tester) async {
    await _open(tester);
    expect(find.byKey(const Key('sleep_shift_button')), findsOneWidget);
    expect(find.byKey(const Key('sleep_pick_button')), findsOneWidget);
    expect(find.byKey(const Key('sleep_keep_button')), findsOneWidget);
    expect(find.text('Geser ke pagi (05.00)'), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictPick), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictKeep), findsOneWidget);
  });

  testWidgets('jam bangun siang: label tidak menyebut "pagi"', (tester) async {
    await _open(tester, shiftedStart: '18:00', morning: false);
    expect(find.text('Geser ke 18.00'), findsOneWidget);
    expect(find.textContaining('pagi'), findsNothing);
  });

  testWidgets('tanpa usulan geser, pilihan geser tidak tampil', (tester) async {
    await _open(tester, shiftedStart: null);
    expect(find.byKey(const Key('sleep_shift_button')), findsNothing);
    expect(find.byKey(const Key('sleep_pick_button')), findsOneWidget);
    expect(find.byKey(const Key('sleep_keep_button')), findsOneWidget);
  });

  testWidgets('tombol geser mengembalikan SleepChoice.shift', (tester) async {
    await _open(tester);
    expect(await _choose(tester, 'sleep_shift_button'), SleepChoice.shift);
    expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
  });

  testWidgets('tombol pindah mengembalikan SleepChoice.pickAnother', (
    tester,
  ) async {
    await _open(tester);
    expect(await _choose(tester, 'sleep_pick_button'), SleepChoice.pickAnother);
  });

  testWidgets('tombol tetap mengembalikan SleepChoice.keep', (tester) async {
    await _open(tester);
    expect(await _choose(tester, 'sleep_keep_button'), SleepChoice.keep);
  });

  testWidgets('ditutup tanpa memilih mengembalikan null', (tester) async {
    await _open(tester);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
    expect(await _result, isNull);
  });

  testWidgets('tidak memakai warna danger/merah (RULE-P052)', (tester) async {
    await _open(tester);
    final BuildContext dialog = tester.element(
      find.byKey(const Key('sleep_conflict_dialog')),
    );
    final Color danger = dialog.rbColors.danger;
    final Iterable<Text> texts = tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(const Key('sleep_conflict_dialog')),
        matching: find.byType(Text),
      ),
    );
    expect(texts, isNotEmpty);
    for (final Text t in texts) {
      expect(t.style?.color, isNot(danger));
    }
    final FilledButton shift = tester.widget<FilledButton>(
      find.byKey(const Key('sleep_shift_button')),
    );
    expect(
      shift.style?.backgroundColor?.resolve(<WidgetState>{}),
      isNot(danger),
    );
  });
}
