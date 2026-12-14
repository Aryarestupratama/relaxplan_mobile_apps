import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/ui/split_success_mark.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Sukses Terapkan (SCR-P16, mockup 12): tugas sudah dibuat. Penanda
/// sukses, judul, keterangan, kartu ringkasan tanggal dan judul, lalu
/// "Lihat jadwal", "Kembali ke Beranda", dan "Batalkan" yang menempel di
/// bawah layar. "Batalkan" tersedia selama `AppConstants.undoWindow` sejak
/// diterapkan (FR-P015, RULE-P085).
class SplitAppliedView extends StatelessWidget {
  const SplitAppliedView({
    required this.applied,
    required this.remainingToday,
    required this.undoClosed,
    required this.now,
    required this.onUndo,
    required this.onSeeSchedule,
    required this.onHome,
    super.key,
  });

  final AppliedPlan applied;
  final int remainingToday;

  /// "Batalkan" sudah tidak berlaku walau waktunya belum habis.
  final bool undoClosed;

  /// Jam sistem (dari `clockProvider`); acuan sisa waktu batal dan tahun
  /// pada tanggal ringkasan.
  final DateTime Function() now;
  final VoidCallback onUndo;
  final VoidCallback onSeeSchedule;
  final VoidCallback onHome;

  /// Paling banyak baris yang ditampilkan sekaligus; lebih dari
  /// [maxAllRows] bagian hanya menampilkan [shownWhenMany] baris pertama
  /// dan sisanya diringkas "+n lainnya" (contoh mockup: 5 bagian, 2 baris).
  static const int maxAllRows = 3;
  static const int shownWhenMany = 2;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      children: <Widget>[
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Center(child: SplitSuccessMark()),
                        SizedBox(height: space.md),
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
                        if (applied.parts.isNotEmpty) ...<Widget>[
                          SizedBox(height: space.lg),
                          _AppliedList(parts: applied.parts, now: now()),
                        ],
                        SizedBox(height: space.md),
                        Text(
                          AppTexts.splitQuotaLeft(remainingToday),
                          key: const Key('split_applied_quota'),
                          style: text.small,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.xs,
            space.screenPadding,
            space.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              FilledButton(
                key: const Key('split_see_schedule'),
                onPressed: onSeeSchedule,
                child: const Text(AppTexts.splitSeeSchedule),
              ),
              SizedBox(height: space.xs),
              TextButton(
                key: const Key('split_home'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    RbSize.touchTarget,
                    RbSize.touchTarget,
                  ),
                ),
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
                    final int seconds = (remaining.inMilliseconds / 1000)
                        .ceil();
                    return _UndoBlock(seconds: seconds, onUndo: onUndo);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Batalkan" (tautan bergaris bawah) dan keterangan sisa waktunya.
class _UndoBlock extends StatelessWidget {
  const _UndoBlock({required this.seconds, required this.onUndo});

  final int seconds;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TextButton(
          key: const Key('split_undo'),
          style: TextButton.styleFrom(
            minimumSize: const Size(RbSize.touchTarget, RbSize.touchTarget),
            foregroundColor: colors.primary,
          ),
          onPressed: onUndo,
          child: Text(
            AppTexts.splitUndo,
            style: const TextStyle(decoration: TextDecoration.underline),
          ),
        ),
        Text.rich(
          key: const Key('split_undo_hint'),
          TextSpan(
            style: text.caption.copyWith(color: colors.textSecondary),
            children: <InlineSpan>[
              const TextSpan(text: AppTexts.splitUndoHintLead),
              TextSpan(
                text: AppTexts.splitUndoHintCountdown(seconds),
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: AppTexts.splitUndoHintTail),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Kartu ringkasan: tanggal dan judul tiap tugas yang baru dibuat. Lebih
/// dari [SplitAppliedView.maxAllRows] bagian diringkas menjadi dua baris
/// pertama dan "+n lainnya".
class _AppliedList extends StatelessWidget {
  const _AppliedList({required this.parts, required this.now});

  final List<AppliedPart> parts;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final colors = context.rbColors;

    final bool collapse = parts.length > SplitAppliedView.maxAllRows;
    final List<AppliedPart> shown = collapse
        ? parts.take(SplitAppliedView.shownWhenMany).toList()
        : parts;
    final int more = parts.length - shown.length;

    return SurfaceCard(
      key: const Key('split_applied_list'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < shown.length; i++) ...<Widget>[
            if (i > 0) SizedBox(height: space.sm),
            Row(
              key: Key('split_applied_item_$i'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: space.xs,
                      end: space.sm,
                    ),
                    child: Container(
                      width: RbSize.splitAppliedBullet,
                      height: RbSize.splitAppliedBullet,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: RbRadius.pill,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    AppTexts.splitAppliedItem(
                      TaskLabels.shortFormDate(shown[i].date, now: now),
                      shown[i].title,
                    ),
                    style: text.small,
                  ),
                ),
              ],
            ),
          ],
          if (more > 0) ...<Widget>[
            SizedBox(height: space.sm),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: RbSize.splitAppliedBullet + space.sm,
              ),
              child: Text(
                AppTexts.splitAppliedMore(more),
                key: const Key('split_applied_more'),
                style: text.caption.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
