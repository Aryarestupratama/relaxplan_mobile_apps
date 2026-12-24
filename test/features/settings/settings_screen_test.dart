import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/settings_screen.dart';

import '../../a11y/a11y_helpers.dart';

const SessionProfile _profile = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: true,
);

class _FakeSession extends SessionController {
  @override
  SessionState build() => const SignedIn(_profile);
}

/// Pengganti [SettingsActions] yang mencatat panggilan tanpa basis data.
class _FakeActions implements SettingsActions {
  _FakeActions({this.ok = true});

  final bool ok;
  final List<String> calls = <String>[];

  @override
  Future<bool> setReminderOffsets(Set<int> selected) async {
    final List<int> sorted = selected.toList()..sort((a, b) => b.compareTo(a));
    calls.add('offsets:${sorted.join(',')}');
    return ok;
  }

  @override
  Future<bool> setDefaultView(String view) async {
    calls.add('view:$view');
    return ok;
  }

  @override
  Future<bool> setSleepConflictHintEnabled({required bool enabled}) async {
    calls.add('hint:$enabled');
    return ok;
  }

  @override
  Future<bool> setPomodoro(PomodoroValues values) async {
    calls.add(
      'pomodoro:${values.focusMinutes},${values.shortBreakMinutes},'
      '${values.longBreakMinutes},${values.cycles}',
    );
    return ok;
  }

  @override
  Future<bool> setDayStartHour(int hour) async {
    calls.add('dayStart:$hour');
    return ok;
  }

  @override
  Future<bool> setPriorityMethod(String method) async {
    calls.add('priorityMethod:$method');
    return ok;
  }

  @override
  Future<bool> setTheme(String theme) async {
    calls.add('theme:$theme');
    return ok;
  }

  @override
  Future<bool> setBedtime(String bedtime) async {
    calls.add('bedtime:$bedtime');
    return ok;
  }

  @override
  Future<bool> setSleepTargetMinutes(int minutes) async {
    calls.add('sleepTarget:$minutes');
    return ok;
  }

  @override
  Future<bool> setSleepReminderEnabled({required bool enabled}) async {
    calls.add('sleepReminder:$enabled');
    return ok;
  }

  @override
  Future<bool> setMidsleepAffirmationEnabled({required bool enabled}) async {
    calls.add('midsleep:$enabled');
    return ok;
  }
}

SettingsRow _row({
  String offsets = '1440,60,0',
  bool hide = false,
  int dayStart = 4,
  bool sleepReminder = true,
  bool midsleep = true,
  String theme = AppConstants.defaultTheme,
}) {
  return SettingsRow(
    id: 'me',
    bedtime: '21:00',
    sleepTargetMinutes: 480,
    sleepReminderEnabled: sleepReminder,
    midsleepAffirmationEnabled: midsleep,
    sleepConflictHintEnabled: true,
    reminderOffsets: offsets,
    hideTitleOnLockscreen: hide,
    dayStartHour: dayStart,
    defaultView: 'list',
    priorityMethod: 'level',
    pomodoroFocusMinutes: AppConstants.defaultPomodoroFocusMinutes,
    pomodoroShortBreakMinutes: AppConstants.defaultPomodoroShortBreakMinutes,
    pomodoroLongBreakMinutes: AppConstants.defaultPomodoroLongBreakMinutes,
    pomodoroCycles: AppConstants.defaultPomodoroCycles,
    theme: theme,
  );
}

Widget _app(_FakeActions actions, {Stream<SettingsRow>? settings}) {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const SettingsScreen()),
      for (final String path in <String>[
        AppRoutes.reminders,
        AppRoutes.sleepSettings,
        AppRoutes.themeSettings,
        AppRoutes.priorityMethod,
        AppRoutes.help,
        AppRoutes.about,
        AppRoutes.categorySettings,
        AppRoutes.editProfile,
        AppRoutes.terms,
        AppRoutes.privacy,
        AppRoutes.crisisContacts,
        AppRoutes.deleteAccount,
      ])
        GoRoute(
          path: path,
          builder: (context, state) => Scaffold(body: Text('layar:$path')),
        ),
    ],
  );
  return ProviderScope(
    overrides: [
      settingsProvider.overrideWith(
        (ref) => settings ?? Stream<SettingsRow>.value(_row()),
      ),
      settingsActionsProvider.overrideWithValue(actions),
      sessionControllerProvider.overrideWith(_FakeSession.new),
      appVersionProvider.overrideWith((ref) async => '0.1.0'),
    ],
    child: MaterialApp.router(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    ),
  );
}

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menampilkan profil, kelompok, dan nilai saat ini', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text('Dewi'), findsOneWidget);
    expect(find.text('dewi@example.test'), findsOneWidget);
    expect(find.text(AppTexts.settingsGroupReminders), findsOneWidget);
    expect(find.text(AppTexts.settingsGroupDisplay), findsOneWidget);
    expect(find.text(AppTexts.settingsGroupAccount), findsOneWidget);
    expect(
      find.text('1 hari sebelum, 1 jam sebelum, Saat tenggat'),
      findsOneWidget,
    );
    expect(find.text('04.00'), findsOneWidget);
    expect(find.text(AppTexts.settingsDefaultViewRow), findsOneWidget);
    expect(find.text(AppTexts.deleteAccountAction), findsOneWidget);
    expect(find.text(AppTexts.crisisTitle), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text(AppTexts.settingsFooter('0.1.0')), findsOneWidget);
    expect(find.byKey(const Key('profile_edit')), findsOneWidget);
    expect(find.text(AppTexts.settingsHelpRow), findsOneWidget);
  });

  testWidgets('baris mockup 36 yang belum berfungsi memberi kabar ramah', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    for (final String label in <String>[AppTexts.settingsHealthRow]) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
      expect(find.text(AppTexts.settingsSoon), findsOneWidget, reason: label);
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();
    }
    expect(actions.calls, isEmpty);
  });

  testWidgets('baris Tampilan jadwal membuka sheet dan menyimpan pilihan', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    // Nilai lama `list` tampil sebagai Jadwal.
    await tester.tap(find.text(AppTexts.settingsDefaultViewRow));
    await tester.pumpAndSettle();
    // Judul sheet sama dengan judul baris di belakangnya.
    expect(find.text(AppTexts.settingsScheduleViewTitle), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('default_view_kanban')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('default_view_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['view:kanban']);
  });

  testWidgets('baris Prioritas membuka layar Cara menilai prioritas', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppTexts.settingsPriorityRow));
    await tester.tap(find.text(AppTexts.settingsPriorityRow));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.priorityMethod}'), findsOneWidget);
  });

  testWidgets('baris Bantuan membuka layar Bantuan & umpan balik', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppTexts.settingsHelpRow));
    await tester.tap(find.text(AppTexts.settingsHelpRow));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.help}'), findsOneWidget);
  });

  testWidgets('Ubah profil membuka layar Ubah profil', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile_edit')));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.editProfile}'), findsOneWidget);
  });

  testWidgets('baris Kategori saya membuka layarnya', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppTexts.settingsCategoriesRow));
    await tester.tap(find.text(AppTexts.settingsCategoriesRow));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.categorySettings}'), findsOneWidget);
  });

  testWidgets('baris Tidur dan istirahat: nilai dan membuka layarnya', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsSleepRow), findsOneWidget);
    expect(find.text('21.00 · 8 jam'), findsOneWidget);

    await tester.tap(find.text(AppTexts.settingsSleepRow));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.sleepSettings}'), findsOneWidget);
  });

  testWidgets('baris Tidur dan istirahat: dua pengingat mati', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        settings: Stream<SettingsRow>.value(
          _row(sleepReminder: false, midsleep: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsSleepOff), findsOneWidget);
  });

  testWidgets('tidak ada saklar sembunyikan judul (OQ-P11)', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hide_title_switch')), findsNothing);
  });

  testWidgets('waktu pengingat: matikan satu pilihan lalu simpan', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsOffsetsRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offset_60')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('offsets_save')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['offsets:1440,0']);
  });

  testWidgets('waktu pengingat: menutup sheet tidak menyimpan', (tester) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsOffsetsRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(AppTexts.close));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });

  testWidgets('selisih lain dari pengaturan ikut tampil di sheet', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        settings: Stream<SettingsRow>.value(_row(offsets: '120,0')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsOffsetsRow));
    await tester.pumpAndSettle();

    expect(find.text('2 jam sebelum'), findsOneWidget);
  });

  testWidgets('jam awal hari: memilih jam lain menyimpannya', (tester) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsDayStartRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('day_start_2')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['dayStart:2']);
  });

  testWidgets('Fokus dan jeda: menampilkan nilai, mengubah, lalu menyimpan', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsFocusValue(25, 5)), findsOneWidget);
    await tester.tap(find.text(AppTexts.settingsFocusRow));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.lifestyleNote), findsOneWidget);
    await tester.tap(find.byKey(const Key('pomodoro_focus_increase')));
    await tester.tap(find.byKey(const Key('pomodoro_short_decrease')));
    await tester.tap(find.byKey(const Key('pomodoro_cycles_increase')));
    await tester.pump();
    expect(find.text('30 menit'), findsOneWidget);
    expect(find.text('4 menit'), findsOneWidget);
    expect(find.text('5 sesi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pomodoro_save_button')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['pomodoro:30,4,15,5']);
  });

  testWidgets('Fokus dan jeda: batas bawah dan atas tidak terlampaui', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsFocusRow));
    await tester.pumpAndSettle();
    for (int i = 0; i < 10; i++) {
      await tester.tap(find.byKey(const Key('pomodoro_short_decrease')));
      await tester.tap(find.byKey(const Key('pomodoro_cycles_increase')));
    }
    await tester.pump();
    expect(find.text('1 menit'), findsOneWidget);
    expect(find.text('8 sesi'), findsOneWidget);
  });

  testWidgets('Fokus dan jeda: menutup tanpa Simpan tidak mengubah apa pun', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsFocusRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pomodoro_focus_increase')));
    await tester.tap(find.byTooltip(AppTexts.close));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });

  testWidgets('jam awal hari: memilih jam yang sama tidak menyimpan', (
    tester,
  ) async {
    _useTallScreen(tester);
    final _FakeActions actions = _FakeActions();
    await tester.pumpWidget(_app(actions));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsDayStartRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('day_start_4')));
    await tester.pumpAndSettle();

    expect(actions.calls, isEmpty);
  });

  testWidgets('gagal menyimpan memberi pesan ramah', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions(ok: false)));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsDayStartRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('day_start_5')));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsSaveFailed), findsOneWidget);
  });

  testWidgets('baris navigasi membuka layar tujuannya', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsNotificationsRow));
    await tester.pumpAndSettle();
    expect(find.text('layar:${AppRoutes.reminders}'), findsOneWidget);
  });

  testWidgets('baris Tema menampilkan nama tema aktif', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        settings: Stream<SettingsRow>.value(_row(theme: 'mint')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.themeMint), findsOneWidget);
    expect(find.text(AppTexts.themeLavender), findsNothing);
  });

  testWidgets('baris Tema membuka halaman Tema', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsThemeRow));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.themeSettings}'), findsOneWidget);
  });

  testWidgets('Hapus akun membuka layar hapus akun', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings_delete_account')));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.deleteAccount}'), findsOneWidget);
  });

  testWidgets('Tentang membuka layar Tentang Relaxplan', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.settingsAboutRow));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.about}'), findsOneWidget);
  });

  testWidgets('galat membaca pengaturan: kartu galat dengan Coba lagi', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(
      _app(
        _FakeActions(),
        settings: Stream<SettingsRow>.error(StateError('x')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.settingsLoadFailed), findsOneWidget);
    expect(find.text(AppTexts.retry), findsOneWidget);
  });

  testWidgets('baris Kontak bantuan membuka layarnya', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeActions()));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppTexts.crisisTitle));
    await tester.pumpAndSettle();

    expect(find.text('layar:${AppRoutes.crisisContacts}'), findsOneWidget);
  });

  testWidgets(
    'aksesibilitas: teks 200%, tanpa overflow, target 48dp, berlabel',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await tester.pumpWidget(_app(_FakeActions()));
      await tester.pumpAndSettle();

      await expectAccessibleTargets(tester);
    },
  );
}
