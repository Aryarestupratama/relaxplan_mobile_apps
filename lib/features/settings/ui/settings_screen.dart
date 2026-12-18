import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/auth/ui/sign_out_flow.dart';
import 'package:relaxplan/features/reminders/state/lock_screen.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/about_sheet.dart';
import 'package:relaxplan/features/settings/ui/day_start_sheet.dart';
import 'package:relaxplan/features/settings/ui/pomodoro_sheet.dart';
import 'package:relaxplan/features/settings/ui/profile_card.dart';
import 'package:relaxplan/features/settings/ui/reminder_offsets_sheet.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/settings_group.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Pengaturan (SCR-P18, FR-P051), bagian Fase 1: profil (hanya baca),
/// pengingat, tampilan dan tugas, akun (termasuk Kontak bantuan, FR-P050),
/// keluar, dan hapus akun. Pengaturan
/// dibaca dan ditulis lewat basis data lokal sehingga layar ini sepenuhnya
/// lokal (tanpa status offline, RULE-P034, RULE-P053).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Izin diminta hanya setelah penjelasan dan atas aksi pengguna
  /// (RULE-P041).
  Future<void> _allowFullScreen(BuildContext context, WidgetRef ref) async {
    final bool agreed = await AppConfirmDialog.show(
      context,
      title: AppTexts.reminderFullScreenTitle,
      message: AppTexts.reminderFullScreenMessage,
      confirmLabel: AppTexts.reminderFullScreenAllow,
    );
    if (agreed) {
      await ref.read(lockScreenProvider).requestFullScreenPermission();
    }
  }

  /// Baris dari mockup 36 yang belum punya fitur (OQ-P94): hanya memberi
  /// kabar ramah, tanpa mengubah data.
  void _soon(BuildContext context) {
    Snack.show(context, AppTexts.settingsSoon);
  }

  Future<void> _saveFailed(BuildContext context) async {
    if (context.mounted) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }

  Future<void> _editOffsets(
    BuildContext context,
    WidgetRef ref,
    SettingsRow settings,
  ) async {
    final Set<int>? chosen = await ReminderOffsetsSheet.show(
      context,
      currentOffsets: settings.reminderOffsets,
    );
    if (chosen == null) {
      return;
    }
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setReminderOffsets(chosen);
    if (!ok && context.mounted) {
      await _saveFailed(context);
    }
  }

  Future<void> _editDayStart(
    BuildContext context,
    WidgetRef ref,
    SettingsRow settings,
  ) async {
    final int? hour = await DayStartSheet.show(
      context,
      currentHour: settings.dayStartHour,
    );
    if (hour == null || hour == settings.dayStartHour) {
      return;
    }
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setDayStartHour(hour);
    if (!ok && context.mounted) {
      await _saveFailed(context);
    }
  }

  Future<void> _editPomodoro(
    BuildContext context,
    WidgetRef ref,
    SettingsRow settings,
  ) async {
    final PomodoroValues current = PomodoroValues(
      focusMinutes: settings.pomodoroFocusMinutes,
      shortBreakMinutes: settings.pomodoroShortBreakMinutes,
      longBreakMinutes: settings.pomodoroLongBreakMinutes,
      cycles: settings.pomodoroCycles,
    );
    final PomodoroValues? chosen = await PomodoroSheet.show(
      context,
      current: current,
    );
    if (chosen == null || chosen == current) {
      return;
    }
    final bool ok = await ref.read(settingsActionsProvider).setPomodoro(chosen);
    if (!ok && context.mounted) {
      await _saveFailed(context);
    }
  }

  Future<void> _toggleHideTitle(
    BuildContext context,
    WidgetRef ref, {
    required bool hide,
  }) async {
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setHideTitleOnLockscreen(hide: hide);
    if (!ok && context.mounted) {
      await _saveFailed(context);
    }
  }

  Future<void> _openAbout(BuildContext context, WidgetRef ref) async {
    final String version = await ref.read(appVersionProvider.future);
    if (context.mounted) {
      await AboutSheet.show(context, version: version);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;
    final colors = context.rbColors;
    final text = context.rbText;
    final String? version = ref.watch(appVersionProvider).value;
    final AsyncValue<SettingsRow> settings = ref.watch(settingsProvider);
    final SessionState session = ref.watch(sessionControllerProvider);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: settings.when(
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stack) => Padding(
            padding: EdgeInsets.all(space.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.settingsLoadFailed,
              onRetry: () => ref.invalidate(settingsProvider),
            ),
          ),
          data: (SettingsRow row) => ListView(
            padding: EdgeInsets.all(space.screenPadding),
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(AppTexts.settingsTitle, style: text.h1),
              ),
              SizedBox(height: space.lg),
              if (session is SignedIn) ...<Widget>[
                ProfileCard(
                  profile: session.profile,
                  onEdit: () => unawaited(context.push(AppRoutes.editProfile)),
                ),
                SizedBox(height: space.sectionGap),
              ],
              SettingsGroup(
                label: AppTexts.settingsGroupReminders,
                rows: <Widget>[
                  SettingsTile(
                    icon: RbIcons.bell,
                    title: AppTexts.settingsNotificationsRow,
                    value: AppTexts.settingsNotificationsValue,
                    onTap: () => unawaited(context.push(AppRoutes.reminders)),
                  ),
                  SettingsTile(
                    icon: RbIcons.sleep,
                    title: AppTexts.settingsSleepRow,
                    value:
                        row.sleepReminderEnabled ||
                            row.midsleepAffirmationEnabled
                        ? AppTexts.settingsSleepValue(
                            row.bedtime,
                            row.sleepTargetMinutes,
                          )
                        : AppTexts.settingsSleepOff,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.sleepSettings)),
                  ),
                  SettingsTile(
                    icon: RbIcons.focus,
                    title: AppTexts.settingsFocusRow,
                    value: AppTexts.settingsFocusValue(
                      row.pomodoroFocusMinutes,
                      row.pomodoroShortBreakMinutes,
                    ),
                    onTap: () => unawaited(_editPomodoro(context, ref, row)),
                  ),
                  SettingsTile(
                    icon: RbIcons.water,
                    title: AppTexts.settingsHealthRow,
                    value: AppTexts.settingsHealthValue,
                    onTap: () => _soon(context),
                  ),
                ],
              ),
              SizedBox(height: space.sectionGap),
              SettingsGroup(
                label: AppTexts.settingsGroupDisplay,
                rows: <Widget>[
                  SettingsTile(
                    icon: RbIcons.theme,
                    title: AppTexts.settingsThemeRow,
                    value: AppTexts.settingsThemeValue,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.themeSettings)),
                  ),
                  SettingsTile(
                    icon: RbIcons.viewPicker,
                    title: AppTexts.settingsDefaultViewRow,
                    value: AppTexts.settingsDefaultViewList,
                  ),
                  SettingsTile(
                    icon: RbIcons.flag,
                    title: AppTexts.settingsPriorityRow,
                    value: AppTexts.settingsPriorityValue,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.priorityMethod)),
                  ),
                  SettingsTile(
                    icon: RbIcons.uncategorized,
                    title: AppTexts.settingsCategoriesRow,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.categorySettings)),
                  ),
                ],
              ),
              SizedBox(height: space.sectionGap),
              // Pengaturan yang sudah ada tetapi tidak digambar di mockup 36
              // (OQ-P94): tetap terjangkau di sini.
              SettingsGroup(
                label: AppTexts.settingsGroupOther,
                rows: <Widget>[
                  SettingsTile(
                    key: const Key('settings_statistics'),
                    icon: RbIcons.check,
                    title: AppTexts.statsTitle,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.statistics)),
                  ),
                  SettingsTile(
                    icon: RbIcons.alarm,
                    title: AppTexts.settingsOffsetsRow,
                    value: SettingsChoices.offsetsSummary(row.reminderOffsets),
                    onTap: () => unawaited(_editOffsets(context, ref, row)),
                  ),
                  SettingsTile(
                    icon: RbIcons.lockKeyhole,
                    title: AppTexts.reminderFullScreenRow,
                    value: AppTexts.reminderFullScreenValue,
                    onTap: () => unawaited(_allowFullScreen(context, ref)),
                  ),
                  MergeSemantics(
                    child: SettingsTile(
                      icon: RbIcons.lockKeyhole,
                      title: AppTexts.settingsHideTitleRow,
                      value: AppTexts.settingsHideTitleValue,
                      onTap: () => unawaited(
                        _toggleHideTitle(
                          context,
                          ref,
                          hide: !row.hideTitleOnLockscreen,
                        ),
                      ),
                      trailing: Switch(
                        key: const Key('hide_title_switch'),
                        value: row.hideTitleOnLockscreen,
                        onChanged: (bool value) => unawaited(
                          _toggleHideTitle(context, ref, hide: value),
                        ),
                      ),
                    ),
                  ),
                  SettingsTile(
                    icon: RbIcons.sunrise,
                    title: AppTexts.settingsDayStartRow,
                    value: AppTexts.settingsDayStartValue(row.dayStartHour),
                    onTap: () => unawaited(_editDayStart(context, ref, row)),
                  ),
                  SettingsTile(
                    icon: RbIcons.crisis,
                    title: AppTexts.crisisTitle,
                    onTap: () =>
                        unawaited(context.push(AppRoutes.crisisContacts)),
                  ),
                  SettingsTile(
                    icon: RbIcons.terms,
                    title: AppTexts.termsLink,
                    onTap: () => unawaited(context.push(AppRoutes.terms)),
                  ),
                  SettingsTile(
                    icon: RbIcons.privacy,
                    title: AppTexts.privacyLink,
                    onTap: () => unawaited(context.push(AppRoutes.privacy)),
                  ),
                ],
              ),
              SizedBox(height: space.sectionGap),
              SettingsGroup(
                label: AppTexts.settingsGroupAccount,
                rows: <Widget>[
                  SettingsTile(
                    icon: RbIcons.feedback,
                    title: AppTexts.settingsHelpRow,
                    onTap: () => unawaited(context.push(AppRoutes.help)),
                  ),
                  SettingsTile(
                    icon: RbIcons.info,
                    title: AppTexts.settingsAboutRow,
                    onTap: () => unawaited(_openAbout(context, ref)),
                  ),
                  SettingsTile(
                    icon: RbIcons.signOut,
                    title: AppTexts.signOutAction,
                    onTap: () => unawaited(confirmAndSignOut(context, ref)),
                  ),
                ],
              ),
              SizedBox(height: space.sectionGap),
              if (version != null) ...<Widget>[
                Text(
                  AppTexts.settingsFooter(version),
                  textAlign: TextAlign.center,
                  style: text.caption.copyWith(color: colors.textSecondary),
                ),
                SizedBox(height: space.sm),
              ],
              Center(
                child: TextButton(
                  key: const Key('settings_delete_account'),
                  style: TextButton.styleFrom(foregroundColor: colors.danger),
                  onPressed: () =>
                      unawaited(context.push(AppRoutes.deleteAccount)),
                  child: const Text(AppTexts.deleteAccountAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
