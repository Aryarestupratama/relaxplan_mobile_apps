import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/sleep_settings_screen.dart';

/// Pengganti [SettingsActions] yang mencatat panggilan tanpa basis data.
class _Actions extends Fake implements SettingsActions {
  _Actions({this.ok = true});

  final bool ok;
  final List<String> calls = <String>[];

  @override
  Future<bool> setBedtime(String bedtime) async {
    calls.add('bedtime:$bedtime');
    return ok;
  }

  @override
  Future<bool> setSleepTargetMinutes(int minutes) async {
    calls.add('target:$minutes');
    return ok;
  }

  @override
  Future<bool> setSleepReminderEnabled({required bool enabled}) async {
    calls.add('reminder:$enabled');
    return ok;
  }

  @override
  Future<bool> setMidsleepAffirmationEnabled({required bool enabled}) async {
    calls.add('midsleep:$enabled');
    return ok;
  }

  @override
  Future<bool> setSleepConflictHintEnabled({required bool enabled}) async {
    calls.add('hint:$enabled');
    return ok;
  }
}

SettingsRow _row({
  String bedtime = '21:00',
  int target = 480,
  bool reminder = true,
  bool midsleep = true,
  bool hint = true,
}) {
  return SettingsRow(
    id: 'me',
    bedtime: bedtime,
    sleepTargetMinutes: target,
    sleepReminderEnabled: reminder,
    midsleepAffirmationEnabled: midsleep,
    sleepConflictHintEnabled: hint,
    reminderOffsets: '1440,60,0',
    hideTitleOnLockscreen: false,
    dayStartHour: 4,
    defaultView: 'list',
    priorityMethod: 'level',
    pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
    pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
    pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
    pomodoroCycles: AppConstants.defaultPomodoroCycles,
  );
}

Widget _app(_Actions actions, {Stream<SettingsRow>? settings}) {
  return ProviderScope(
    overrides: [
      settingsProvider.overrideWith(
        (ref) => settings ?? Stream<SettingsRow>.value(_row()),
      ),
      settingsActionsProvider.overrideWithValue(actions),
    ],
    child: MaterialApp(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const SleepSettingsScreen(),
    ),
  );
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menampilkan nilai, pesan tengah tidur, dan catatan gaya hidup', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pumpAndSettle();

    // Mockup 38: tanpa judul di bilah atas; kartu sambutan jadi judul.
    expect(find.text(AppTexts.sleepTitle), findsNothing);
    expect(find.text(AppTexts.sleepHeadline), findsOneWidget);
    expect(find.text('21.00'), findsOneWidget);
    expect(find.text('8 jam'), findsOneWidget);
    // 21.00 + setengah dari 8 jam = 01.00 (FR-P025).
    expect(
      find.text('Sekitar pukul 01.00, tanpa suara'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sleep_reminder_switch')), findsOneWidget);
    expect(find.byKey(const Key('sleep_affirmation_switch')), findsOneWidget);
    expect(find.byKey(const Key('sleep_conflict_hint_switch')), findsOneWidget);
    expect(find.text(AppTexts.sleepConflictHintRow), findsOneWidget);
    // RULE-P046, FR-P050.
    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
  });

  testWidgets('saklar pengingat jam tidur memanggil aksi', (tester) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_reminder_switch')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['reminder:false']);
  });

  testWidgets('saklar pesan tengah tidur terpisah dari pengingat jam tidur', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_affirmation_switch')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['midsleep:false']);
  });

  testWidgets('saklar saran jam tidur memanggil aksi (FR-P026)', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_conflict_hint_switch')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['hint:false']);
  });

  testWidgets('saran jam tidur yang mati dinyalakan lewat ketuk baris', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(
      _app(actions, settings: Stream<SettingsRow>.value(_row(hint: false))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.sleepConflictHintRow));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['hint:true']);
  });

  testWidgets('mengetuk barisnya juga mengganti saklar', (tester) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.sleepAffirmationRow));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['midsleep:false']);
  });

  testWidgets('saklar yang mati dinyalakan kembali', (tester) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(
      _app(actions, settings: Stream<SettingsRow>.value(_row(reminder: false))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_reminder_switch')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['reminder:true']);
  });

  testWidgets('target tidur: tambah dan kurang setengah jam', (tester) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_target_increase')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sleep_target_decrease')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['target:510', 'target:450']);
  });

  testWidgets('target tidur: di batas tidak menulis apa pun', (tester) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(
      _app(actions, settings: Stream<SettingsRow>.value(_row(target: 240))),
    );
    await tester.pumpAndSettle();

    expect(find.text('4 jam'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sleep_target_decrease')));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });

  testWidgets('target tidak bulat jam tampil dengan menit', (tester) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(_Actions(), settings: Stream<SettingsRow>.value(_row(target: 450))),
    );
    await tester.pumpAndSettle();

    expect(find.text('7 jam 30 menit'), findsOneWidget);
    expect(
      find.text('Sekitar pukul 00.45, tanpa suara'),
      findsOneWidget,
    );
  });

  testWidgets('pil jam tidur membuka pemilih jam; ditutup tanpa menyimpan', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_bedtime_pill')));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);

    // Ketuk di luar dialog (penghalang) menutupnya tanpa pilihan.
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();

    expect(find.byType(TimePickerDialog), findsNothing);
    expect(actions.calls, isEmpty);
  });

  testWidgets('gagal menyimpan memberi pesan ramah', (tester) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions(ok: false)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_reminder_switch')));
    await tester.pump();

    expect(find.text(AppTexts.settingsSaveFailed), findsOneWidget);
  });

  testWidgets('galat membaca pengaturan: pesan dengan Coba lagi', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _Actions(),
        settings: Stream<SettingsRow>.error(StateError('gagal')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsLoadFailed), findsOneWidget);
    expect(find.byKey(const Key('sleep_reminder_switch')), findsNothing);
  });

  testWidgets('Atur akhir pekan memberi kabar segera hadir (OQ-P96)', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_weekend_row')));
    await tester.pump();

    expect(find.text(AppTexts.sleepWeekendRow), findsOneWidget);
    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
  });

  testWidgets('menampilkan jam bangun dan pratinjau pesan (mockup 26)', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(_app(_Actions()));
    await tester.pumpAndSettle();

    // 21.00 + 8 jam = 05.00.
    expect(
      tester.widget<Text>(find.byKey(const Key('sleep_wake_time'))).data,
      '05.00',
    );
    expect(find.text(AppTexts.sleepReminderBody), findsOneWidget);
    expect(find.text(AppTexts.sleepAffirmationBody), findsOneWidget);
    expect(find.text('Muncul pukul 21.00'), findsOneWidget);
    expect(find.text(AppTexts.sleepAffirmationNote), findsOneWidget);
  });

  testWidgets('saklar utama mematikan kedua pengingat sekaligus', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_master_switch')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['reminder:false', 'midsleep:false']);
  });

  testWidgets('saklar utama menyala bila salah satu pengingat menyala', (
    tester,
  ) async {
    _tall(tester);
    await tester.pumpWidget(
      _app(
        _Actions(),
        settings: Stream<SettingsRow>.value(
          _row(reminder: false, midsleep: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Switch>(find.byKey(const Key('sleep_master_switch'))).value,
      isTrue,
    );
  });

  testWidgets('Simpan pengaturan memberi tahu bahwa sudah tersimpan', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = _Actions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sleep_done_button')));
    await tester.pump();

    expect(find.text(AppTexts.sleepSaved), findsOneWidget);
    // Perubahan sudah tersimpan saat diubah; tombol tidak menulis lagi.
    expect(actions.calls, isEmpty);
  });
}
