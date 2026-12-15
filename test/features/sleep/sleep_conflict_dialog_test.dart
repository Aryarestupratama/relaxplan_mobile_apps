import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/sleep/ui/sleep_conflict_dialog.dart';

/// Hasil dialog yang sedang dibuka oleh [_open].
late Future<SleepChoice?> _result;

Future<void> _open(
  WidgetTester tester, {
  String? shiftedStart = '05:00',
  bool morning = true,
  String startTime = '22:30',
  double textScale = 1,
}) async {
  late BuildContext context;
  await tester.pumpWidget(
    MaterialApp(
      theme: RbTheme.light(),
      builder: (BuildContext c, Widget? child) => MediaQuery(
        data: MediaQuery.of(c)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      ),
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
    startTime: startTime,
    shiftedStart: shiftedStart,
    shiftedIsMorning: morning,
  );
  await tester.pumpAndSettle();
}

/// Memilih kartu [optionKey] (bila diberikan), lalu menekan "Terapkan".
Future<SleepChoice?> _apply(WidgetTester tester, {String? optionKey}) async {
  if (optionKey != null) {
    await tester.tap(find.byKey(Key(optionKey)));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(const Key('sleep_apply_button')));
  await tester.pumpAndSettle();
  return _result;
}

/// Kartu terpilih menampilkan lingkaran centang di dalamnya.
bool _selected(String key) => find
    .descendant(of: find.byKey(Key(key)), matching: find.byIcon(RbIcons.check))
    .evaluate()
    .isNotEmpty;

void main() {
  testWidgets('memuat judul, kalimat pembuka dengan jam, dan catatan', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text(AppTexts.sleepConflictTitle), findsOneWidget);
    expect(
      find.text(
        'Tugas ini dijadwalkan pukul 22.30. '
        'Mau digeser supaya kamu tetap cukup istirahat?',
      ),
      findsOneWidget,
    );
    expect(find.text(AppTexts.sleepConflictDecision), findsOneWidget);
    // RULE-P046: layar yang menyentuh tidur memuat catatan gaya hidup.
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
  });

  testWidgets('tiga kartu pilihan, tombol Terapkan, dan Kembali tampil', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byKey(const Key('sleep_shift_option')), findsOneWidget);
    expect(find.byKey(const Key('sleep_pick_option')), findsOneWidget);
    expect(find.byKey(const Key('sleep_keep_option')), findsOneWidget);
    expect(find.text('Geser ke pagi, 05.00'), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictPick), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictPickHint), findsOneWidget);
    expect(find.text('Tetap pukul 22.30'), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictKeepHint), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictApply), findsOneWidget);
    expect(find.text(AppTexts.back), findsOneWidget);
  });

  testWidgets('geser diberi chip Disarankan dan terpilih lebih dulu', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text(AppTexts.sleepConflictRecommended), findsOneWidget);
    expect(_selected('sleep_shift_option'), isTrue);
    expect(_selected('sleep_pick_option'), isFalse);
    expect(_selected('sleep_keep_option'), isFalse);
  });

  testWidgets('jam bangun siang: label tidak menyebut "pagi"', (tester) async {
    await _open(tester, shiftedStart: '18:00', morning: false);
    expect(find.text('Geser ke 18.00'), findsOneWidget);
    expect(find.textContaining('pagi'), findsNothing);
  });

  testWidgets('tanpa usulan geser: tanpa kartu geser dan chip', (tester) async {
    await _open(tester, shiftedStart: null);
    expect(find.byKey(const Key('sleep_shift_option')), findsNothing);
    expect(find.text(AppTexts.sleepConflictRecommended), findsNothing);
    expect(find.byKey(const Key('sleep_pick_option')), findsOneWidget);
    expect(find.byKey(const Key('sleep_keep_option')), findsOneWidget);
    // Pilihan awal yang paling aman: tidak mengubah apa pun.
    expect(_selected('sleep_pick_option'), isTrue);
  });

  testWidgets('mengetuk kartu memindahkan pilihan tanpa menutup dialog', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.byKey(const Key('sleep_keep_option')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sleep_conflict_dialog')), findsOneWidget);
    expect(_selected('sleep_keep_option'), isTrue);
    expect(_selected('sleep_shift_option'), isFalse);
  });

  testWidgets('Terapkan tanpa mengubah pilihan mengembalikan geser', (
    tester,
  ) async {
    await _open(tester);
    expect(await _apply(tester), SleepChoice.shift);
    expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
  });

  testWidgets('memilih pindah lalu Terapkan mengembalikan pickAnother', (
    tester,
  ) async {
    await _open(tester);
    expect(
      await _apply(tester, optionKey: 'sleep_pick_option'),
      SleepChoice.pickAnother,
    );
  });

  testWidgets('memilih tetap lalu Terapkan mengembalikan keep', (tester) async {
    await _open(tester);
    expect(
      await _apply(tester, optionKey: 'sleep_keep_option'),
      SleepChoice.keep,
    );
  });

  testWidgets('Kembali menutup dialog dengan null', (tester) async {
    await _open(tester);
    await tester.tap(find.byKey(const Key('sleep_back_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
    expect(await _result, isNull);
  });

  testWidgets('ditutup tanpa memilih mengembalikan null', (tester) async {
    await _open(tester);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sleep_conflict_dialog')), findsNothing);
    expect(await _result, isNull);
  });

  testWidgets('teks 200%: isi tetap utuh dan tombol memenuhi target sentuh', (
    tester,
  ) async {
    await _open(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    final Finder apply = find.byKey(const Key('sleep_apply_button'));
    await tester.ensureVisible(apply);
    await tester.pumpAndSettle();
    expect(tester.getSize(apply).height, greaterThanOrEqualTo(48));
    for (final String key in <String>[
      'sleep_shift_option',
      'sleep_pick_option',
      'sleep_keep_option',
    ]) {
      expect(
        tester.getSize(find.byKey(Key(key))).height,
        greaterThanOrEqualTo(48),
      );
    }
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
    final FilledButton apply = tester.widget<FilledButton>(
      find.byKey(const Key('sleep_apply_button')),
    );
    expect(
      apply.style?.backgroundColor?.resolve(<WidgetState>{}),
      isNot(danger),
    );
  });
}
