import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/bedtime_picker.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_values.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/stats/ui/stats_cards.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Kartu "Semalam tidur jam berapa?" (FR-P035): mencatat, mengubah, dan
/// menghapus tidur satu malam, di atas rincian Tidur & istirahat.
///
/// Tanggal yang dicatat adalah tanggal bangun; chip memilih 7 hari terakhir.
/// Jam bawaan: jam tidur dari Pengaturan dan jam bangun = jam tidur + target.
/// Tanpa streak, tanpa tanda untuk malam yang tidak dicatat (RULE-P046).
class SleepLogCard extends ConsumerStatefulWidget {
  const SleepLogCard({super.key});

  @override
  ConsumerState<SleepLogCard> createState() => _SleepLogCardState();
}

class _SleepLogCardState extends ConsumerState<SleepLogCard> {
  /// Tanggal bangun yang dipilih; null berarti hari ini.
  String? _date;
  bool _editing = false;

  /// Isian yang sedang diubah (`HH:mm`); null berarti memakai bawaan.
  String? _bed;
  String? _wake;
  bool _saving = false;
  final ScrollController _chips = ScrollController();

  @override
  void dispose() {
    _chips.dispose();
    super.dispose();
  }

  void _scrollChips() {
    final ScrollPosition position = _chips.position;
    unawaited(
      _chips.animateTo(
        math.min(position.pixels + 160, position.maxScrollExtent),
        duration: RbMotion.resolve(context, RbMotion.feedback),
        curve: RbMotion.curve,
      ),
    );
  }

  void _select(String date) {
    setState(() {
      _date = date;
      _editing = false;
      _bed = null;
      _wake = null;
    });
  }

  String _label(String date, String today) {
    if (date == today) {
      return AppTexts.sleepCardLastNight;
    }
    final DateTime? parsed = FloatingTime.parseDate(date);
    return parsed == null ? date : AppTexts.sleepCardDay(parsed);
  }

  Future<void> _pick({required bool bed, required String current}) async {
    final String? chosen = await BedtimePicker.pick(context, current);
    if (chosen == null || !mounted) {
      return;
    }
    setState(() {
      if (bed) {
        _bed = chosen;
      } else {
        _wake = chosen;
      }
    });
  }

  Future<void> _save(String date, String bed, String wake) async {
    setState(() => _saving = true);
    try {
      await ref
          .read(sleepLogRepositoryProvider)
          .save(sleepDate: date, bedtime: bed, wakeTime: wake);
      if (!mounted) {
        return;
      }
      setState(() {
        _editing = false;
        _bed = null;
        _wake = null;
      });
    } on Exception {
      if (mounted) {
        Snack.show(context, AppTexts.settingsSaveFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete(String date, String label) async {
    final bool ok = await AppConfirmDialog.show(
      context,
      title: AppTexts.sleepCardDeleteTitle,
      message: AppTexts.sleepCardDeleteMessage(label),
      confirmLabel: AppTexts.sleepCardDelete,
      destructive: true,
    );
    if (!ok || !mounted) {
      return;
    }
    try {
      await ref.read(sleepLogRepositoryProvider).deleteByDate(date);
      if (mounted) {
        setState(() {
          _editing = false;
          _bed = null;
          _wake = null;
        });
      }
    } on Exception {
      if (mounted) {
        Snack.show(context, AppTexts.settingsSaveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final SettingsRow? settings = ref.watch(settingsProvider).value;
    final DayClock clock = DayClock(dayStartHour: settings?.dayStartHour ?? 4);
    final String today = clock.displayDate(ref.watch(clockProvider)());
    final String date = _date ?? today;
    final List<String> dates = SleepLogValues.recentDates(today);
    final String label = _label(date, today);
    final bool isToday = date == today;

    final SleepLog? record = _find(ref.watch(sleepLogsProvider).value, date);
    final SleepLog? shown = _editing ? null : record;

    final String bedDefault = settings?.bedtime ?? '21:00';
    final String bed = _bed ?? record?.bedtime ?? bedDefault;
    final String wake =
        _wake ??
        record?.wakeTime ??
        SleepLogValues.defaultWake(bed, settings?.sleepTargetMinutes ?? 480);

    final String title = shown != null
        ? (isToday
              ? AppTexts.sleepCardRecordedTitle
              : AppTexts.sleepCardRecordedTitleFor(label))
        : (isToday
              ? AppTexts.sleepCardTitle
              : AppTexts.sleepCardTitleFor(label));

    return KeyedSubtree(
      key: const Key('sleep_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: text.h3),
                ),
              ),
              if (shown != null)
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: space.md * 0.875,
                    backgroundColor: context.rbColors.soft,
                    child: Icon(
                      RbIcons.check,
                      size: RbSize.iconStatus,
                      color: context.rbColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: space.md),
          Row(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  controller: _chips,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (int i = 0; i < dates.length; i++) ...<Widget>[
                        if (i > 0) SizedBox(width: space.sm),
                        StatsPill(
                          key: Key('sleep_card_chip_$i'),
                          label: _label(dates[i], today),
                          selected: dates[i] == date,
                          check: true,
                          onTap: () => _select(dates[i]),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: AppTexts.sleepCardMoreDates,
                icon: const Icon(RbIcons.chevronRight, size: RbSize.iconSmall),
                onPressed: _scrollChips,
              ),
            ],
          ),
          SizedBox(height: space.md),
          if (shown != null)
            _recorded(shown, label)
          else
            _form(date, bed, wake),
        ],
      ),
    );
  }

  static SleepLog? _find(List<SleepLog>? logs, String date) {
    for (final SleepLog log in logs ?? const <SleepLog>[]) {
      if (log.sleepDate == date) {
        return log;
      }
    }
    return null;
  }

  Widget _form(String date, String bed, String wake) {
    final text = context.rbText;
    final space = context.rbSpace;
    final rc = context.rbColors;
    final SleepTimeIssue? issue = SleepLogValues.issue(bed, wake);
    final int? minutes = SleepLogValues.durationMinutes(bed, wake);
    final Widget bedField = _TimeField(
      fieldKey: const Key('sleep_card_bed'),
      label: AppTexts.sleepCardBed,
      icon: RbIcons.sleep,
      value: bed,
      invalid: issue != null,
      onTap: () => unawaited(_pick(bed: true, current: bed)),
    );
    final Widget wakeField = _TimeField(
      fieldKey: const Key('sleep_card_wake'),
      label: AppTexts.sleepCardWake,
      icon: RbIcons.periodNoon,
      value: wake,
      invalid: issue != null,
      onTap: () => unawaited(_pick(bed: false, current: wake)),
    );
    // Teks besar (200%): kolom jam ditumpuk agar tidak terpotong.
    final bool large = MediaQuery.textScalerOf(context).scale(1) > 1.4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (large) ...<Widget>[
          bedField,
          SizedBox(height: space.md),
          wakeField,
        ] else
          Row(
            children: <Widget>[
              Expanded(child: bedField),
              SizedBox(width: space.md),
              Expanded(child: wakeField),
            ],
          ),
        SizedBox(height: space.md),
        if (issue == null && minutes != null)
          Row(
            key: const Key('sleep_card_duration'),
            children: <Widget>[
              const ExcludeSemantics(
                child: Icon(RbIcons.clock, size: RbSize.iconSmall),
              ),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  '${AppTexts.sleepCardDurationLabel}: '
                  '${AppTexts.sleepCardDuration(minutes)}',
                  style: text.small.copyWith(color: rc.text),
                ),
              ),
            ],
          )
        else
          Semantics(
            liveRegion: true,
            container: true,
            child: Row(
              key: const Key('sleep_card_issue'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(
                    RbIcons.warning,
                    size: RbSize.iconSmall,
                    color: rc.warning,
                  ),
                ),
                SizedBox(width: space.sm),
                Expanded(
                  child: Text(
                    issue == SleepTimeIssue.sameTime
                        ? AppTexts.sleepCardIssueSame
                        : AppTexts.sleepCardIssueRange,
                    style: text.small.copyWith(color: rc.warning),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: space.md),
        SizedBox(
          width: double.infinity,
          child: TapShrink(
            child: FilledButton(
              key: const Key('sleep_card_save'),
              // Saat isian tidak valid: putih bergaris (mockup varian galat).
              style: FilledButton.styleFrom(
                disabledBackgroundColor: rc.surfaceAlt,
                disabledForegroundColor: rc.textSecondary,
              ),
              onPressed: issue != null || _saving
                  ? null
                  : () => unawaited(_save(date, bed, wake)),
              child: const Text(AppTexts.sleepCardSave),
            ),
          ),
        ),
        SizedBox(height: space.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                RbIcons.lock,
                size: RbSize.iconSmall,
                color: rc.textSecondary,
              ),
            ),
            SizedBox(width: space.sm),
            Flexible(
              child: Text(
                AppTexts.sleepCardPrivacy,
                style: text.caption.copyWith(color: rc.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _recorded(SleepLog log, String label) {
    final text = context.rbText;
    final space = context.rbSpace;
    final colors = context.rbColors;
    final int minutes =
        SleepLogValues.durationMinutes(log.bedtime, log.wakeTime) ?? 0;
    Widget cell(String name, String value, Key key) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(name, style: text.caption.copyWith(color: colors.textSecondary)),
          SizedBox(height: space.xs),
          Text(value, key: key, style: text.h3),
        ],
      ),
    );
    Widget action(
      Key key,
      String label,
      Color background,
      VoidCallback onTap,
    ) => Expanded(
      child: TapShrink(
        child: OutlinedButton(
          key: key,
          style: OutlinedButton.styleFrom(
            backgroundColor: background,
            foregroundColor: colors.primary,
            side: BorderSide(color: colors.hairline),
            minimumSize: const Size.fromHeight(RbSize.touchTarget),
          ),
          onPressed: onTap,
          child: Text(label),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: colors.surfaceAlt,
            borderRadius: RbRadius.card,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              cell(
                AppTexts.sleepCardBed,
                AppTexts.clockText(log.bedtime),
                const Key('sleep_card_recorded_bed'),
              ),
              cell(
                AppTexts.sleepCardWake,
                AppTexts.clockText(log.wakeTime),
                const Key('sleep_card_recorded_wake'),
              ),
              cell(
                AppTexts.sleepCardDurationLabel,
                AppTexts.sleepCardDuration(minutes),
                const Key('sleep_card_recorded_duration'),
              ),
            ],
          ),
        ),
        SizedBox(height: space.md),
        Row(
          spacing: space.sm,
          children: <Widget>[
            action(
              const Key('sleep_card_edit'),
              AppTexts.sleepCardEdit,
              colors.surfaceAlt,
              () => setState(() {
                _editing = true;
                _bed = log.bedtime;
                _wake = log.wakeTime;
              }),
            ),
            action(
              const Key('sleep_card_delete'),
              AppTexts.sleepCardDelete,
              colors.card,
              () => unawaited(_delete(log.sleepDate, label)),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.fieldKey,
    required this.label,
    required this.icon,
    required this.value,
    required this.onTap,
    this.invalid = false,
  });

  final Key fieldKey;
  final String label;
  final IconData icon;

  /// `HH:mm`.
  final String value;
  final VoidCallback onTap;

  /// Tepi berwarna peringatan bila pasangan jamnya tidak valid.
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String shown = AppTexts.clockText(value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: text.small.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: space.xs),
        Semantics(
          button: true,
          label: '$label, $shown',
          excludeSemantics: true,
          child: InkWell(
            key: fieldKey,
            onTap: onTap,
            borderRadius: RbRadius.input,
            child: Container(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              padding: EdgeInsets.symmetric(horizontal: space.md),
              decoration: BoxDecoration(
                color: invalid
                    ? colors.warning.withValues(alpha: 0.06)
                    : colors.card,
                borderRadius: RbRadius.card,
                border: Border.all(
                  color: invalid
                      ? colors.warning.withValues(alpha: 0.5)
                      : colors.border,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(icon, size: RbSize.iconSmall, color: colors.primary),
                  SizedBox(width: space.sm),
                  Expanded(child: Text(shown, style: text.body)),
                  Icon(
                    RbIcons.expand,
                    size: RbSize.iconSmall,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
