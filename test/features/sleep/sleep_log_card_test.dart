import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/ui/sleep_log_card.dart';

SettingsRow _row() => SettingsRow(
  id: 'me',
  bedtime: '21:00',
  sleepTargetMinutes: 480,
  sleepReminderEnabled: true,
  midsleepAffirmationEnabled: true,
  sleepConflictHintEnabled: true,
  reminderOffsets: '1440,60,0',
  hideTitleOnLockscreen: false,
  dayStartHour: 4,
  defaultView: 'list',
  priorityMethod: 'level',
  pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
  pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
  pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
  pomodoroCycles: AppConstants.defaultPomodoroCycles,
  theme: AppConstants.defaultTheme,
);

// Senin 14 Des 2026; hari tampilan 2026-12-14.
final DateTime _now = DateTime(2026, 12, 14, 9);

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => _now),
          settingsProvider.overrideWith(
            (ref) => Stream<SettingsRow>.value(_row()),
          ),
        ],
        child: MaterialApp(
          theme: RbTheme.light(),
          home: const Scaffold(
            body: SingleChildScrollView(child: SleepLogCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> insert(String id, String date, String bed, String wake) {
    return db
        .into(db.sleepLogs)
        .insert(
          SleepLogsCompanion.insert(
            id: id,
            sleepDate: date,
            bedtime: bed,
            wakeTime: wake,
            createdAt: '2026-12-14T00:00:00.000Z',
            updatedAt: '2026-12-14T00:00:00.000Z',
          ),
        );
  }

  /// Melepas pohon widget agar timer penutup aliran drift selesai sebelum
  /// tes berakhir.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data!;

  testWidgets('bawaan: jam tidur Pengaturan, bangun = tidur + target', (
    tester,
  ) async {
    await open(tester);

    expect(find.text(AppTexts.sleepCardTitle), findsOneWidget);
    expect(find.text(AppTexts.sleepCardLastNight), findsOneWidget);
    expect(find.text('21.00'), findsOneWidget);
    expect(find.text('05.00'), findsOneWidget);
    expect(find.text('Durasi: 8 j 0 m'), findsOneWidget);
    expect(find.text(AppTexts.sleepCardPrivacy), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('sleep_card_save')))
          .onPressed,
      isNotNull,
    );
    await close(tester);
  });

  testWidgets('Simpan menulis catatan dan menampilkan ringkasannya', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('sleep_card_save')));
    await tester.pumpAndSettle();

    final SleepLog row = await db.select(db.sleepLogs).getSingle();
    expect(row.sleepDate, '2026-12-14');
    expect(row.bedtime, '21:00');
    expect(row.wakeTime, '05:00');

    expect(find.text(AppTexts.sleepCardRecordedTitle), findsOneWidget);
    expect(textOf(tester, const Key('sleep_card_recorded_bed')), '21.00');
    expect(textOf(tester, const Key('sleep_card_recorded_wake')), '05.00');
    expect(
      textOf(tester, const Key('sleep_card_recorded_duration')),
      '8 j 0 m',
    );
    expect(find.byKey(const Key('sleep_card_edit')), findsOneWidget);
    expect(find.byKey(const Key('sleep_card_delete')), findsOneWidget);
    await close(tester);
  });

  testWidgets('chip tanggal lain memilih tanggal bangun itu', (tester) async {
    await insert('a', '2026-12-14', '22:30', '06:00');
    await open(tester);
    expect(find.text(AppTexts.sleepCardRecordedTitle), findsOneWidget);

    await tester.tap(find.byKey(const Key('sleep_card_chip_1')));
    await tester.pumpAndSettle();

    expect(find.text('Min, 13 Des'), findsOneWidget);
    expect(
      find.text(AppTexts.sleepCardTitleFor('Min, 13 Des')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sleep_card_save')), findsOneWidget);

    await tester.tap(find.byKey(const Key('sleep_card_save')));
    await tester.pumpAndSettle();
    final List<SleepLog> rows = await db.select(db.sleepLogs).get();
    expect(rows.map((SleepLog r) => r.sleepDate).toSet(), <String>{
      '2026-12-14',
      '2026-12-13',
    });
    expect(
      find.text(AppTexts.sleepCardRecordedTitleFor('Min, 13 Des')),
      findsOneWidget,
    );
    await close(tester);
  });

  testWidgets('Ubah mengisi form dari catatan dan Simpan memperbaruinya', (
    tester,
  ) async {
    await insert('a', '2026-12-14', '22:30', '06:00');
    await open(tester);

    await tester.tap(find.byKey(const Key('sleep_card_edit')));
    await tester.pumpAndSettle();
    expect(find.text('22.30'), findsOneWidget);
    expect(find.text('06.00'), findsOneWidget);
    expect(find.text('Durasi: 7 j 30 m'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sleep_card_save')));
    await tester.pumpAndSettle();
    final SleepLog row = await db.select(db.sleepLogs).getSingle();
    expect(row.id, 'a');
    expect(find.byKey(const Key('sleep_card_edit')), findsOneWidget);
    await close(tester);
  });

  testWidgets('Hapus meminta konfirmasi lalu menghapus catatan', (
    tester,
  ) async {
    await insert('a', '2026-12-14', '22:30', '06:00');
    await open(tester);

    await tester.tap(find.byKey(const Key('sleep_card_delete')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.sleepCardDeleteTitle), findsOneWidget);

    // Batal: catatan tetap.
    await tester.tap(find.text(AppTexts.cancel));
    await tester.pumpAndSettle();
    expect((await db.select(db.sleepLogs).getSingle()).isDeleted, isFalse);

    await tester.tap(find.byKey(const Key('sleep_card_delete')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(AppTexts.sleepCardDelete),
      ),
    );
    await tester.pumpAndSettle();

    expect((await db.select(db.sleepLogs).getSingle()).isDeleted, isTrue);
    expect(find.text(AppTexts.sleepCardTitle), findsOneWidget);
    expect(find.byKey(const Key('sleep_card_save')), findsOneWidget);
    await close(tester);
  });

  testWidgets('jam sama: peringatan dan Simpan nonaktif', (tester) async {
    await insert('a', '2026-12-14', '22:00', '22:00');
    await open(tester);
    await tester.tap(find.byKey(const Key('sleep_card_edit')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.sleepCardIssueSame), findsOneWidget);
    expect(find.byKey(const Key('sleep_card_duration')), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('sleep_card_save')))
          .onPressed,
      isNull,
    );
    await close(tester);
  });

  testWidgets(
    'durasi di luar 1 sampai 16 jam: peringatan dan Simpan nonaktif',
    (tester) async {
      await insert('a', '2026-12-14', '08:00', '01:00');
      await open(tester);
      await tester.tap(find.byKey(const Key('sleep_card_edit')));
      await tester.pumpAndSettle();

      expect(find.text(AppTexts.sleepCardIssueRange), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('sleep_card_save')))
            .onPressed,
        isNull,
      );
      await close(tester);
    },
  );
}
