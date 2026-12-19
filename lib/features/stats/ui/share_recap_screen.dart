import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/stats/ui/donut_painter.dart';
import 'package:relaxplan/features/stats/ui/share_target_sheet.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Bagikan rekap: pratinjau kartu rekap dan pilihannya (lanjutan SCR-P42).
/// Baru tampilan: gaya dan sakelar belum mengubah kartu, dan tidak ada yang
/// dibagikan atau disimpan (RULE-P031, OQ-P100d).
class ShareRecapScreen extends ConsumerStatefulWidget {
  const ShareRecapScreen({super.key});

  @override
  ConsumerState<ShareRecapScreen> createState() => _ShareRecapScreenState();
}

class _ShareRecapScreenState extends ConsumerState<ShareRecapScreen> {
  int _style = 0;
  final List<bool> _show = <bool>[false, false, false];

  void _soon() => Snack.show(context, AppTexts.settingsSoon);

  // Snack ditampilkan setelah sheet tertutup agar tidak tertutup olehnya.
  Future<void> _openTargets() async {
    final bool? picked = await showShareTargetSheet(context);
    if (picked == true && mounted) {
      _soon();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(
        backgroundColor: colors.pageBg,
        centerTitle: false,
        leading: IconButton(
          key: const Key('share_close'),
          tooltip: AppTexts.recapClose,
          icon: const Icon(RbIcons.close),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.statsRecap),
        ),
        title: Text(AppTexts.recapShare, style: text.h3),
      ),
      body: ListView(
        padding: EdgeInsets.all(space.screenPadding),
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 264),
              child: _preview(),
            ),
          ),
          SizedBox(height: space.sectionGap),
          Text(AppTexts.shareStyleTitle, style: text.h3),
          SizedBox(height: space.sm),
          Wrap(
            spacing: space.sm,
            runSpacing: space.sm,
            children: <Widget>[
              for (int i = 0; i < AppTexts.shareStyles.length; i++)
                AppChip(
                  key: Key('share_style_$i'),
                  label: AppTexts.shareStyles[i],
                  selected: _style == i,
                  onTap: () => setState(() => _style = i),
                ),
            ],
          ),
          SizedBox(height: space.sectionGap),
          Text(AppTexts.shareShowTitle, style: text.h3),
          SizedBox(height: space.sm),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (
                  int i = 0;
                  i < AppTexts.shareOptions.length;
                  i++
                ) ...<Widget>[
                  if (i > 0) Divider(height: 1, color: colors.border),
                  SwitchListTile(
                    key: Key('share_option_$i'),
                    title: Text(AppTexts.shareOptions[i], style: text.body),
                    subtitle: Text(
                      AppTexts.shareOptionNote,
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                    value: _show[i],
                    onChanged: (bool value) => setState(() => _show[i] = value),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: colors.card,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.md,
              space.screenPadding,
              space.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilledButton.icon(
                  key: const Key('share_send'),
                  onPressed: () => unawaited(_openTargets()),
                  icon: const Icon(RbIcons.share),
                  label: const Text(AppTexts.shareAction),
                ),
                SizedBox(height: space.xs),
                TextButton(
                  key: const Key('share_save'),
                  onPressed: _soon,
                  child: const Text(AppTexts.shareSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _preview() {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime monday = WeekStats.mondayOf(ref.watch(clockProvider)());
    final List<FocusSession> focus =
        ref.watch(statsFocusProvider).value ?? const <FocusSession>[];
    final WeekStats stats = WeekStats.from(
      monday: monday,
      tasks: ref.watch(tasksProvider).value ?? const <Task>[],
      focus: focus,
    );
    // Hanya sesi fokus yang selesai penuh; jeda tidak dihitung.
    final int sessions = focus
        .where(
          (FocusSession s) =>
              s.kind == 'focus' &&
              s.completed &&
              !s.isDeleted &&
              WeekStats.dayIndex(monday, s.startedAt) != null,
        )
        .length;
    final List<int> best = stats.bestDays;
    final String bestDay = switch (best.length) {
      0 => '–',
      1 => AppTexts.statsDayNames[best.first],
      _ => <String>[for (final int i in best) AppTexts.statsDays[i]].join(', '),
    };

    return SurfaceCard(
      key: const Key('share_preview'),
      child: Column(
        children: <Widget>[
          Wrap(
            spacing: space.sm,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Text(AppTexts.shareCardTitle, style: text.caption),
              Text(
                AppTexts.statsRange(
                  monday,
                  DateTime(monday.year, monday.month, monday.day + 6),
                ),
                style: text.caption.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
          SizedBox(height: space.md),
          SizedBox(
            width: 128,
            height: 128,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: <Widget>[
                // Hiasan lavender di belakang donat (mockup).
                Positioned(
                  right: -36,
                  top: 4,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: colors.softLavender,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                CustomPaint(
                  size: const Size.square(128),
                  painter: DonutPainter(
                    values: <int>[
                      for (final entry in stats.byCategory) entry.value,
                    ],
                    fills: <Color>[
                      colors.primary,
                      colors.softLavender,
                      colors.border,
                    ],
                    track: colors.surfaceAlt,
                    stroke: 12,
                  ),
                ),
                // Mengecil bila skala teks besar agar tetap di dalam donat.
                SizedBox(
                  width: 92,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: <Widget>[
                        Text('${stats.done}', style: text.h1),
                        Text(AppTexts.recapDoneLabel, style: text.caption),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: space.md),
          Text(
            stats.done > 0 ? AppTexts.shareHeadline : AppTexts.recapTitleQuiet,
            textAlign: TextAlign.center,
            style: text.h3,
          ),
          SizedBox(height: space.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: space.xs,
              children: <Widget>[
                _stat(
                  AppTexts.statsDuration(stats.focusSeconds),
                  AppTexts.shareFocusUnit,
                ),
                _stat(
                  AppTexts.shareSessions(sessions),
                  AppTexts.shareSessionUnit,
                ),
                _stat(bestDay, AppTexts.shareBestUnit),
              ],
            ),
          ),
          SizedBox(height: space.md),
          Text(
            AppTexts.shareAppName,
            style: text.caption.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            AppTexts.shareTagline,
            textAlign: TextAlign.center,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String unit) {
    final colors = context.rbColors;
    final text = context.rbText;
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(context.rbSpace.xs),
        decoration: BoxDecoration(
          border: Border.all(color: colors.border),
          borderRadius: RbRadius.input,
        ),
        child: Column(
          children: <Widget>[
            Text(
              value,
              textAlign: TextAlign.center,
              style: text.caption.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              unit,
              textAlign: TextAlign.center,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
