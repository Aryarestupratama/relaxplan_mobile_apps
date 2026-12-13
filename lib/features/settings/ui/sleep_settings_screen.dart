import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/sleep_clock.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/sleep_saver.dart';
import 'package:relaxplan/features/settings/ui/sleep_timing_card.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';
import 'package:relaxplan/shared/widgets/settings_group.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Pengaturan tidur dan istirahat (SCR-P31, FR-P025, FR-P050): jam tidur,
/// target tidur, serta dua pengingat yang dapat dimatikan terpisah
/// (pengingat jam tidur dan pesan tanpa suara di tengah tidur). Sepenuhnya
/// lokal: dibaca dari dan ditulis ke basis data lokal (RULE-P034), jadi
/// tanpa status offline. Memuat catatan "saran gaya hidup" (RULE-P046).
class SleepSettingsScreen extends ConsumerWidget {
  const SleepSettingsScreen({super.key});

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function(SettingsActions actions) change,
  ) async {
    final bool ok = await change(ref.read(settingsActionsProvider));
    if (!ok && context.mounted) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;
    final AsyncValue<SettingsRow> settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppTexts.sleepTitle)),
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
          data: (SettingsRow row) {
            final String? midsleep = SleepClock.midsleepTime(
              row.bedtime,
              row.sleepTargetMinutes,
            );
            return ListView(
              padding: EdgeInsets.all(space.screenPadding),
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(AppTexts.sleepHeadline, style: text.h2),
                ),
                SizedBox(height: space.sm),
                Text(
                  AppTexts.sleepIntro,
                  style: text.body.copyWith(color: colors.textSecondary),
                ),
                SizedBox(height: space.sectionGap),
                SleepTimingCard(
                  bedtime: row.bedtime,
                  targetMinutes: row.sleepTargetMinutes,
                  onBedtimeChanged: (String value) =>
                      unawaited(SleepSaver.saveBedtime(context, ref, value)),
                  onTargetChanged: (int value) =>
                      unawaited(SleepSaver.saveTarget(context, ref, value)),
                ),
                SizedBox(height: space.sectionGap),
                SettingsGroup(
                  label: AppTexts.sleepGroupReminders,
                  rows: <Widget>[
                    MergeSemantics(
                      child: SettingsTile(
                        icon: RbIcons.bell,
                        title: AppTexts.sleepReminderRow,
                        value: AppTexts.sleepReminderHint,
                        onTap: () => unawaited(
                          _save(
                            context,
                            ref,
                            (SettingsActions a) => a.setSleepReminderEnabled(
                              enabled: !row.sleepReminderEnabled,
                            ),
                          ),
                        ),
                        trailing: Switch(
                          key: const Key('sleep_reminder_switch'),
                          value: row.sleepReminderEnabled,
                          onChanged: (bool value) => unawaited(
                            _save(
                              context,
                              ref,
                              (SettingsActions a) =>
                                  a.setSleepReminderEnabled(enabled: value),
                            ),
                          ),
                        ),
                      ),
                    ),
                    MergeSemantics(
                      child: SettingsTile(
                        icon: RbIcons.sleep,
                        title: AppTexts.sleepAffirmationRow,
                        value: midsleep == null
                            ? null
                            : AppTexts.sleepAffirmationHint(midsleep),
                        onTap: () => unawaited(
                          _save(
                            context,
                            ref,
                            (SettingsActions a) =>
                                a.setMidsleepAffirmationEnabled(
                                  enabled: !row.midsleepAffirmationEnabled,
                                ),
                          ),
                        ),
                        trailing: Switch(
                          key: const Key('sleep_affirmation_switch'),
                          value: row.midsleepAffirmationEnabled,
                          onChanged: (bool value) => unawaited(
                            _save(
                              context,
                              ref,
                              (SettingsActions a) =>
                                  a.setMidsleepAffirmationEnabled(
                                    enabled: value,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: space.sectionGap),
                SettingsGroup(
                  label: AppTexts.sleepGroupSuggestions,
                  rows: <Widget>[
                    MergeSemantics(
                      child: SettingsTile(
                        icon: RbIcons.sleep,
                        title: AppTexts.sleepConflictHintRow,
                        value: AppTexts.sleepConflictHintHint,
                        onTap: () => unawaited(
                          _save(
                            context,
                            ref,
                            (SettingsActions a) =>
                                a.setSleepConflictHintEnabled(
                                  enabled: !row.sleepConflictHintEnabled,
                                ),
                          ),
                        ),
                        trailing: Switch(
                          key: const Key('sleep_conflict_hint_switch'),
                          value: row.sleepConflictHintEnabled,
                          onChanged: (bool value) => unawaited(
                            _save(
                              context,
                              ref,
                              (SettingsActions a) =>
                                  a.setSleepConflictHintEnabled(enabled: value),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: space.sectionGap),
                const LifestyleNote(),
              ],
            );
          },
        ),
      ),
    );
  }
}
