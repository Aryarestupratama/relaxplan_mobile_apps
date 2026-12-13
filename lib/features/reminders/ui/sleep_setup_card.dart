import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/sleep_saver.dart';
import 'package:relaxplan/features/settings/ui/sleep_timing_card.dart';
import 'package:relaxplan/shared/widgets/lifestyle_note.dart';

/// Jam tidur di Penyiapan (SCR-P07, FR-P025): jam tidur dan target tidur
/// dengan penjelasan singkat dan catatan "saran gaya hidup" (RULE-P046).
/// Pengingatnya menyala sesuai bawaan dan dapat dimatikan di Pengaturan.
///
/// Bila pengaturan belum terbaca atau gagal dibaca, kartu tidak tampil:
/// Penyiapan izin notifikasi tidak boleh terhalang olehnya.
class SleepSetupCard extends ConsumerWidget {
  const SleepSetupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsRow? row = ref.watch(settingsProvider).value;
    if (row == null) {
      return const SizedBox.shrink();
    }
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: space.cardGap),
        Semantics(
          header: true,
          child: Text(AppTexts.setupSleepTitle, style: text.h3),
        ),
        SizedBox(height: space.xs),
        Text(
          AppTexts.setupSleepHint,
          style: text.small.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: space.sm),
        SleepTimingCard(
          bedtime: row.bedtime,
          targetMinutes: row.sleepTargetMinutes,
          onBedtimeChanged: (String value) =>
              unawaited(SleepSaver.saveBedtime(context, ref, value)),
          onTargetChanged: (int value) =>
              unawaited(SleepSaver.saveTarget(context, ref, value)),
        ),
        SizedBox(height: space.sm),
        const LifestyleNote(),
      ],
    );
  }
}
