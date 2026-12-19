import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/state/theme_providers.dart';

const SignedIn _signedIn = SignedIn(
  SessionProfile(name: 'Uji', email: 'uji@example.test', emailVerified: true),
);

class _Session extends SessionController {
  _Session(this.initial);

  final SessionState initial;

  @override
  SessionState build() => initial;

  void set(SessionState next) => state = next;
}

SettingsRow _row(String theme) => SettingsRow(
  id: 'me',
  bedtime: '22:30',
  sleepTargetMinutes: 450,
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
  theme: theme,
);

ProviderContainer _container(
  _Session session,
  Stream<SettingsRow> settings,
) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      sessionControllerProvider.overrideWith(() => session),
      settingsProvider.overrideWith((ref) => settings),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<RbThemeId> _resolve(
  SessionState state,
  SettingsRow row,
) async {
  final ProviderContainer container = _container(
    _Session(state),
    Stream<SettingsRow>.value(row),
  );
  // Listener menjaga kedua provider tetap hidup selama ditunggu. Saat
  // SignedOut, activeThemeProvider tidak memantau pengaturan, jadi
  // settingsProvider didengarkan langsung.
  container.listen<AsyncValue<SettingsRow>>(
    settingsProvider,
    (previous, next) {},
  );
  final ProviderSubscription<RbThemeId> sub = container.listen<RbThemeId>(
    activeThemeProvider,
    (previous, next) {},
  );
  await container.read(settingsProvider.future);
  return sub.read();
}

void main() {
  test('sudah masuk: tema dari pengaturan lokal', () async {
    expect(await _resolve(_signedIn, _row('mawar')), RbThemeId.mawar);
    expect(await _resolve(_signedIn, _row('persik')), RbThemeId.persik);
  });

  test('belum masuk atau keluar: Lavender', () async {
    expect(
      await _resolve(const SignedOut(), _row('mawar')),
      RbThemeId.lavender,
    );
  });

  test('sesi masih dibaca: mengikuti baris lokal (tanpa berkedip)', () async {
    expect(
      await _resolve(const SessionLoading(), _row('mint')),
      RbThemeId.mint,
    );
  });

  test('nilai tak dikenal atau belum terbaca: Lavender', () async {
    expect(await _resolve(_signedIn, _row('biru')), RbThemeId.lavender);

    final StreamController<SettingsRow> pending =
        StreamController<SettingsRow>();
    addTearDown(pending.close);
    final ProviderContainer container = _container(
      _Session(_signedIn),
      pending.stream,
    );
    expect(container.read(activeThemeProvider), RbThemeId.lavender);
  });

  test('sinkron pertama menulis tema dari server: tema berganti', () async {
    final StreamController<SettingsRow> rows =
        StreamController<SettingsRow>();
    addTearDown(rows.close);
    final ProviderContainer container = _container(
      _Session(_signedIn),
      rows.stream,
    );
    final List<RbThemeId> seen = <RbThemeId>[];
    container.listen<RbThemeId>(
      activeThemeProvider,
      (previous, next) => seen.add(next),
      fireImmediately: true,
    );

    rows.add(_row('lavender'));
    await container.read(settingsProvider.future);
    rows.add(_row('langit'));
    await Future<void>.delayed(Duration.zero);

    expect(container.read(activeThemeProvider), RbThemeId.langit);
    expect(seen.last, RbThemeId.langit);
  });

  test('keluar akun: kembali ke Lavender', () async {
    final _Session session = _Session(_signedIn);
    final ProviderContainer container = _container(
      session,
      Stream<SettingsRow>.value(_row('ungu')),
    );
    final ProviderSubscription<RbThemeId> sub = container.listen<RbThemeId>(
      activeThemeProvider,
      (previous, next) {},
    );
    await container.read(settingsProvider.future);
    expect(sub.read(), RbThemeId.ungu);

    session.set(const SignedOut());
    expect(sub.read(), RbThemeId.lavender);
  });

  testWidgets('MaterialApp memakai palet tema aktif', (tester) async {
    final _Session session = _Session(_signedIn);
    final StreamController<SettingsRow> rows =
        StreamController<SettingsRow>();
    addTearDown(rows.close);
    late RbColors colors;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(() => session),
          settingsProvider.overrideWith((ref) => rows.stream),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: RbTheme.light(id: ref.watch(activeThemeProvider)),
            home: Builder(
              builder: (context) {
                colors = context.rbColors;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    expect(colors.primary, RbColors.of(RbThemeId.lavender).primary);

    rows.add(_row('mawar'));
    await tester.pumpAndSettle();
    expect(colors.primary, RbColors.of(RbThemeId.mawar).primary);
    expect(colors.text, RbColors.of(RbThemeId.mawar).ink);
  });
}
