import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';

/// Sukses Terapkan (SCR-P16): tugas sudah dibuat. "Batalkan" tersedia
/// selama `AppConstants.undoWindow` sejak diterapkan (FR-P015, RULE-P085).
class SplitAppliedView extends StatelessWidget {
  const SplitAppliedView({
    required this.applied,
    required this.remainingToday,
    required this.undoClosed,
    required this.now,
    required this.onUndo,
    required this.onSeeTasks,
    required this.onHome,
    super.key,
  });

  final AppliedPlan applied;
  final int remainingToday;

  /// "Batalkan" sudah tidak berlaku walau waktunya belum habis.
  final bool undoClosed;

  /// Jam sistem (dari `clockProvider`); acuan sisa waktu batal.
  final DateTime Function() now;
  final VoidCallback onUndo;
  final VoidCallback onSeeTasks;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: RbSize.illustration,
                height: RbSize.illustration,
                decoration: BoxDecoration(
                  color: colors.softMint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  RbIcons.check,
                  size: RbSize.icon,
                  color: colors.primary,
                ),
              ),
            ),
            SizedBox(height: space.lg),
            Semantics(
              liveRegion: true,
              container: true,
              child: Column(
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      AppTexts.splitAppliedTitle,
                      style: text.h2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: space.sm),
                  Text(
                    AppTexts.splitAppliedMessage(applied.taskCount),
                    style: text.body,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: space.xs),
            Text(
              AppTexts.splitQuotaLeft(remainingToday),
              key: const Key('split_applied_quota'),
              style: text.small,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: space.xl),
            FilledButton(
              key: const Key('split_see_tasks'),
              onPressed: onSeeTasks,
              child: const Text(AppTexts.splitSeeTasks),
            ),
            SizedBox(height: space.sm),
            OutlinedButton(
              key: const Key('split_home'),
              onPressed: onHome,
              child: const Text(AppTexts.splitBackHome),
            ),
            if (!undoClosed)
              CountdownBuilder(
                until: applied.appliedAt.add(AppConstants.undoWindow),
                now: now,
                builder: (BuildContext context, Duration remaining) {
                  if (remaining == Duration.zero) {
                    return const SizedBox.shrink();
                  }
                  final int seconds = (remaining.inMilliseconds / 1000).ceil();
                  return Padding(
                    padding: EdgeInsets.only(top: space.sm),
                    child: TextButton(
                      key: const Key('split_undo'),
                      onPressed: onUndo,
                      child: Text(AppTexts.splitUndoLabel(seconds)),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
