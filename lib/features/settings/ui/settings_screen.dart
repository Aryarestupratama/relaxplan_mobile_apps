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
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/auth/ui/sign_out_flow.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/reminders/state/lock_screen.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/state/theme_labels.dart';
import 'package:relaxplan/features/settings/ui/day_start_sheet.dart';
import 'package:relaxplan/features/settings/ui/default_view_sheet.dart';
import 'package:relaxplan/features/settings/ui/pomodoro_sheet.dart';
import 'package:relaxplan/features/settings/ui/profile_card.dart';
import 'package:relaxplan/features/settings/ui/reminder_offsets_sheet.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/settings_group.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;
    final colors = context.rbColors;
    final text = context.rbText;
    final String? version = ref.watch(appVersionProvider).value;
    final AsyncValue<SettingsRow> settings = ref.watch(settingsProvider);
    final SessionState session = ref.watch(sessionControllerProvider);
    final bool? notificationsOn = ref.watch(notificationsEnabledProvider).value;
    final Widget divider = Divider(
      height: RbSize.borderWidth,
      thickness: RbSize.borderWidth,
      color: colors.hairline,
    );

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
              Staggered(
                duration: RbMotion.appearLong,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(AppTexts.settingsTitle, style: text.h1),
                  ),
                  SizedBox(height: space.lg),
                  if (session is SignedIn) ...<Widget>[
                    ProfileCard(profile: session.profile),
                    divider,
                    SizedBox(height: space.lg),
                  ],
                  SettingsGroup(
                    plain: true,
                    label: AppTexts.settingsGroupReminders,
                    rows: <Widget>[
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.bell,
                        title: AppTexts.settingsNotificationsRow,
                        value: switch (notificationsOn) {
                          true => AppTexts.settingsNotificationsOn,
                          false => AppTexts.settingsNotificationsOff,
                          null => null,
                        },
                        // Status dibaca ulang sepulang dari layar pengingat.
                        onTap: () => unawaited(
                          context.push(AppRoutes.reminders).then((_) {
                            if (context.mounted) {
                              ref.invalidate(notificationsEnabledProvider);
                            }
                          }),
                        ),
                      ),
                      SettingsTile(
                        plain: true,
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
                        plain: true,
                        icon: RbIcons.focus,
                        title: AppTexts.settingsFocusRow,
                        value: AppTexts.settingsFocusValue(
                          row.pomodoroFocusMinutes,
                          row.pomodoroShortBreakMinutes,
                        ),
                        onTap: () =>
                            unawaited(_editPomodoro(context, ref, row)),
                      ),
                    ],
                  ),
                  SizedBox(height: space.lg),
                  SettingsGroup(
                    plain: true,
                    label: AppTexts.settingsGroupDisplay,
                    rows: <Widget>[
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.theme,
                        title: AppTexts.settingsThemeRow,
                        value: themeLabel(RbThemeId.fromId(row.theme)),
                        valueDot: colors.primary,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.themeSettings)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.viewPicker,
                        title: AppTexts.settingsDefaultViewRow,
                        value: defaultViewLabel(
                          ViewOption.fromDefaultView(row.defaultView),
                        ),
                        onTap: () => unawaited(showDefaultViewSheet(context)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.flag,
                        title: AppTexts.settingsPriorityRow,
                        subtitle: AppTexts.settingsPriorityValue,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.priorityMethod)),
                      ),
                      SettingsTile(
                        plain: true,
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
                    plain: true,
                    label: AppTexts.settingsGroupOther,
                    rows: <Widget>[
                      SettingsTile(
                        plain: true,
                        key: const Key('settings_events'),
                        icon: RbIcons.calendar,
                        title: AppTexts.eventsTitle,
                        onTap: () => unawaited(context.push(AppRoutes.events)),
                      ),
                      SettingsTile(
                        plain: true,
                        key: const Key('settings_statistics'),
                        icon: RbIcons.check,
                        title: AppTexts.statsTitle,
                        onTap: () =>
                            unawaited(context.push(AppRoutes.statistics)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.alarm,
                        title: AppTexts.settingsOffsetsRow,
                        subtitle: SettingsChoices.offsetsSummary(
                          row.reminderOffsets,
                        ),
                        onTap: () => unawaited(_editOffsets(context, ref, row)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.lockKeyhole,
                        title: AppTexts.reminderFullScreenRow,
                        subtitle: AppTexts.reminderFullScreenValue,
                        onTap: () => unawaited(_allowFullScreen(context, ref)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.sunrise,
                        title: AppTexts.settingsDayStartRow,
                        value: AppTexts.settingsDayStartValue(row.dayStartHour),
                        onTap: () =>
                            unawaited(_editDayStart(context, ref, row)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.terms,
                        title: AppTexts.termsLink,
                        onTap: () => unawaited(context.push(AppRoutes.terms)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.privacy,
                        title: AppTexts.privacyLink,
                        onTap: () => unawaited(context.push(AppRoutes.privacy)),
                      ),
                    ],
                  ),
                  SizedBox(height: space.lg),
                  SettingsGroup(
                    plain: true,
                    label: AppTexts.settingsGroupAccount,
                    rows: <Widget>[
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.feedback,
                        title: AppTexts.settingsHelpRow,
                        onTap: () => unawaited(context.push(AppRoutes.help)),
                      ),
                      SettingsTile(
                        plain: true,
                        icon: RbIcons.info,
                        title: AppTexts.settingsAboutRow,
                        onTap: () => unawaited(context.push(AppRoutes.about)),
                      ),
                      SettingsTile(
                        plain: true,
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
                  divider,
                  SizedBox(height: space.xs),
                  Center(
                    child: TextButton.icon(
                      key: const Key('settings_delete_account'),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.danger,
                      ),
                      onPressed: () =>
                          unawaited(context.push(AppRoutes.deleteAccount)),
                      icon: const Icon(RbIcons.delete, size: RbSize.iconSmall),
                      label: const Text(AppTexts.deleteAccountAction),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
