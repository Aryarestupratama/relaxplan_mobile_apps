import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/state/theme_providers.dart';
import 'package:relaxplan/features/settings/ui/theme_screen.dart';

import '../../a11y/a11y_helpers.dart';

const SignedIn _signedIn = SignedIn(
  SessionProfile(name: 'Uji', email: 'uji@example.test', emailVerified: true),
);

class _Session extends SessionController {
  @override
  SessionState build() => _signedIn;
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

/// Menyimpan tema ke aliran pengaturan, seperti repositori sungguhan.
class _Actions extends Fake implements SettingsActions {
  _Actions(this._stream, {this.ok = true});

  final StreamController<SettingsRow> _stream;
  final bool ok;
  final List<String> calls = <String>[];

  @override
  Future<bool> setTheme(String theme) async {
    calls.add(theme);
    if (ok) {
      _stream.add(_row(theme));
    }
    return ok;
  }
}

class _Harness extends ConsumerWidget {
  const _Harness();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: RbTheme.light(id: ref.watch(activeThemeProvider)),
      home: const ThemeScreen(),
    );
  }
}

Future<_Actions> _pump(
  WidgetTester tester, {
  String theme = 'lavender',
  bool ok = true,
}) async {
  final StreamController<SettingsRow> stream =
      StreamController<SettingsRow>.broadcast();
  addTearDown(stream.close);
  final _Actions actions = _Actions(stream, ok: ok);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(_Session.new),
        settingsProvider.overrideWith((ref) async* {
          yield _row(theme);
          yield* stream.stream;
        }),
        settingsActionsProvider.overrideWithValue(actions),
      ],
      child: const _Harness(),
    ),
  );
  await tester.pumpAndSettle();
  return actions;
}

Color _previewButtonColor(WidgetTester tester) {
  final FilledButton button = tester.widget<FilledButton>(
    find.byKey(const Key('theme_preview_button')),
  );
  return button.style!.backgroundColor!.resolve(<WidgetState>{})!;
}

Color _applyButtonColor(WidgetTester tester) {
  return Theme.of(
    tester.element(find.byKey(const Key('theme_apply'))),
  ).colorScheme.primary;
}

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menampilkan pratinjau dan enam pilihan; tema aktif terpilih', (
    tester,
  ) async {
    _tall(tester);
    await _pump(tester);

    expect(find.text(AppTexts.themeTitle), findsOneWidget);
    expect(find.text(AppTexts.themePreview), findsOneWidget);
    expect(find.text(AppTexts.themePreviewTask), findsOneWidget);
    for (final String name in <String>[
      AppTexts.themeLavender,
      AppTexts.themePurple,
      AppTexts.themeRose,
      AppTexts.themeMint,
      AppTexts.themeSky,
      AppTexts.themePeach,
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(
      _previewButtonColor(tester),
      RbColors.of(RbThemeId.lavender).primary,
    );
  });

  testWidgets('pilihan awal mengikuti tema aktif dari pengaturan', (
    tester,
  ) async {
    _tall(tester);
    await _pump(tester, theme: 'mawar');

    expect(_previewButtonColor(tester), RbColors.of(RbThemeId.mawar).primary);
  });

  testWidgets('memilih tema hanya mengubah pratinjau, tidak menyimpan', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = await _pump(tester);
    final Color appBefore = _applyButtonColor(tester);

    await tester.tap(find.byKey(const Key('theme_option_mint')));
    await tester.pumpAndSettle();

    expect(_previewButtonColor(tester), RbColors.of(RbThemeId.mint).primary);
    expect(actions.calls, isEmpty);
    expect(_applyButtonColor(tester), appBefore);
  });

  testWidgets('Terapkan tema menyimpan pilihan dan seluruh aplikasi berganti', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = await _pump(tester);

    await tester.tap(find.byKey(const Key('theme_option_langit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('theme_apply')));
    await tester.pumpAndSettle();

    expect(actions.calls, <String>['langit']);
    expect(
      _applyButtonColor(tester),
      RbColors.of(RbThemeId.langit).primary,
    );
    expect(find.text(AppTexts.settingsSaveFailed), findsNothing);
  });

  testWidgets('gagal menyimpan: pesan umum dan tema tidak berganti', (
    tester,
  ) async {
    _tall(tester);
    final _Actions actions = await _pump(tester, ok: false);
    final Color appBefore = _applyButtonColor(tester);

    await tester.tap(find.byKey(const Key('theme_option_persik')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('theme_apply')));
    await tester.pump();

    expect(actions.calls, <String>['persik']);
    expect(find.text(AppTexts.settingsSaveFailed), findsOneWidget);
    expect(_applyButtonColor(tester), appBefore);
  });

  testWidgets(
    'aksesibilitas: teks 200%, tanpa overflow, target 48dp, berlabel',
    (tester) async {
      useNarrowScreenWithLargeText(tester);
      await _pump(tester);

      await expectAccessibleTargets(tester);
    },
  );
}
