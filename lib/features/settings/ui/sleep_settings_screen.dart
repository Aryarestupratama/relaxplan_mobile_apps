import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/sleep_clock.dart';
import 'package:relaxplan/features/settings/state/settings_actions.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/sleep_reminder_card.dart';
import 'package:relaxplan/features/settings/ui/sleep_saver.dart';
import 'package:relaxplan/features/settings/ui/sleep_timing_card.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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

  /// Saklar utama: menyalakan atau mematikan kedua pengingat sekaligus.
  Future<void> _setAll(
    BuildContext context,
    WidgetRef ref, {
    required bool enabled,
  }) {
    return _save(context, ref, (SettingsActions a) async {
      final bool first = await a.setSleepReminderEnabled(enabled: enabled);
      final bool second = await a.setMidsleepAffirmationEnabled(
        enabled: enabled,
      );
      return first && second;
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;
    final AsyncValue<SettingsRow> settings = ref.watch(settingsProvider);
    final Widget divider = Divider(
      height: RbSize.borderWidth,
      thickness: RbSize.borderWidth,
      color: colors.hairline,
    );

    return Scaffold(
      backgroundColor: context.rbColors.surfaceAlt,
      appBar: AppBar(backgroundColor: context.rbColors.surfaceAlt),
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
            final bool anyReminder =
                row.sleepReminderEnabled || row.midsleepAffirmationEnabled;
            return Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(space.screenPadding),
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(AppTexts.sleepTitle, style: text.h2),
                      ),
                      SizedBox(height: space.lg),
                      SoftPanel(
                        child: MergeSemantics(
                          child: InkWell(
                            onTap: () => unawaited(
                              _setAll(context, ref, enabled: !anyReminder),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: space.lg,
                                vertical: space.sm,
                              ),
                              child: Row(
                                spacing: space.sm,
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      AppTexts.sleepMasterRow,
                                      style: text.small.copyWith(
                                        color: colors.text,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    key: const Key('sleep_master_switch'),
                                    value: anyReminder,
                                    onChanged: (bool value) => unawaited(
                                      _setAll(context, ref, enabled: value),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: space.lg),
                      SleepTimingCard(
                        bedtime: row.bedtime,
                        targetMinutes: row.sleepTargetMinutes,
                        wakeTime: SleepClock.wakeTime(
                          row.bedtime,
                          row.sleepTargetMinutes,
                        ),
                        onBedtimeChanged: (String value) => unawaited(
                          SleepSaver.saveBedtime(context, ref, value),
                        ),
                        onTargetChanged: (int value) => unawaited(
                          SleepSaver.saveTarget(context, ref, value),
                        ),
                      ),
                      SizedBox(height: space.lg),
                      Semantics(
                        header: true,
                        child: Text(
                          AppTexts.sleepGroupReceived,
                          style: text.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(height: space.sm),
                      SoftPanel(
                        child: Column(
                          children: <Widget>[
                            SleepReminderCard(
                              plain: true,
                              title: AppTexts.sleepReminderRow,
                              value: row.sleepReminderEnabled,
                              switchKey: const Key('sleep_reminder_switch'),
                              preview: AppTexts.sleepReminderBody,
                              caption: AppTexts.sleepReminderAt(row.bedtime),
                              onChanged: (bool value) => unawaited(
                                _save(
                                  context,
                                  ref,
                                  (SettingsActions a) =>
                                      a.setSleepReminderEnabled(enabled: value),
                                ),
                              ),
                            ),
                            divider,
                            SleepReminderCard(
                              plain: true,
                              title: AppTexts.sleepAffirmationRow,
                              value: row.midsleepAffirmationEnabled,
                              switchKey: const Key('sleep_affirmation_switch'),
                              preview: AppTexts.sleepAffirmationBody,
                              caption: midsleep == null
                                  ? null
                                  : AppTexts.sleepAffirmationHint(midsleep),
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
                            divider,
                            SleepReminderCard(
                              plain: true,
                              title: AppTexts.sleepConflictHintRow,
                              value: row.sleepConflictHintEnabled,
                              switchKey: const Key(
                                'sleep_conflict_hint_switch',
                              ),
                              description: AppTexts.sleepConflictHintHint,
                              onChanged: (bool value) => unawaited(
                                _save(
                                  context,
                                  ref,
                                  (SettingsActions a) =>
                                      a.setSleepConflictHintEnabled(
                                        enabled: value,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(space.screenPadding),
                  child: SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: RbRadius.pill,
                        boxShadow: RbShadow.panel(colors),
                      ),
                      child: TapShrink(
                        child: FilledButton(
                          key: const Key('sleep_done_button'),
                          onPressed: () {
                            Snack.show(context, AppTexts.sleepSaved);
                            unawaited(Navigator.of(context).maybePop());
                          },
                          child: const Text(AppTexts.sleepSaveButton),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
