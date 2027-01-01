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
import 'package:relaxplan/shared/widgets/staggered.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Sukses Terapkan (SCR-P16, mockup 16): tugas sudah dibuat. Ikon centang,
/// judul, keterangan (rata kiri), daftar ringkasan judul dengan tanggal dan
/// jam, lalu "Lihat jadwal", "Kembali ke Beranda", dan "Batalkan" yang
/// menempel di bawah layar. "Batalkan" tersedia selama `AppConstants.undoWindow` sejak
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
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return ColoredBox(
      color: colors.pageBg,
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(space.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: EdgeInsets.symmetric(vertical: space.lg),
                    decoration: BoxDecoration(
                      color: colors.softMint,
                      borderRadius: RbRadius.panel,
                    ),
                    child: const Center(
                      child: SplitSuccessMark(key: Key('split_success_mark')),
                    ),
                  ),
                  SizedBox(height: space.md),
                  // Judul, keterangan, daftar, dan sisa jatah muncul
                  // bergantian 100 ms (TASK-P145).
                  Staggered(
                    duration: const Duration(milliseconds: 833),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Semantics(
                        liveRegion: true,
                        container: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                AppTexts.splitAppliedTitle,
                                style: text.h2,
                              ),
                            ),
                            SizedBox(height: space.xs),
                            Text(
                              AppTexts.splitAppliedMessage(applied.taskCount),
                              style: text.small.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (applied.parts.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: space.lg),
                          child: _AppliedList(parts: applied.parts, now: now()),
                        ),
                      Padding(
                        padding: EdgeInsets.only(top: space.md),
                        child: Text(
                          AppTexts.splitQuotaLeft(remainingToday),
                          key: const Key('split_applied_quota'),
                          style: text.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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
                if (!undoClosed)
                  CountdownBuilder(
                    until: applied.appliedAt.add(AppConstants.undoWindow),
                    now: now,
                    builder: (BuildContext context, Duration remaining) {
                      if (remaining == Duration.zero) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(bottom: space.sm),
                        child: _UndoBlock(remaining: remaining, onUndo: onUndo),
                      );
                    },
                  ),
                TapShrink(
                  child: FilledButton(
                    key: const Key('split_see_schedule'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, RbSize.touchTarget),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: onSeeSchedule,
                    child: const Text(AppTexts.splitSeeSchedule),
                  ),
                ),
                SizedBox(height: space.xs),
                TextButton(
                  key: const Key('split_home'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      RbSize.touchTarget,
                      RbSize.touchTarget,
                    ),
                    foregroundColor: colors.primary,
                  ),
                  onPressed: onHome,
                  child: const Text(AppTexts.splitBackHome),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kotak "Bisa dibatalkan dalam n detik", tombol "Batalkan", dan garis sisa
/// waktu di tepi bawahnya.
class _UndoBlock extends StatelessWidget {
  const _UndoBlock({required this.remaining, required this.onUndo});

  final Duration remaining;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int seconds = (remaining.inMilliseconds / 1000).ceil();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: space.sm),
      decoration: BoxDecoration(
        border: Border.all(color: colors.hairline),
        borderRadius: RbRadius.input,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${AppTexts.splitUndoHintLead}'
                  '${AppTexts.splitUndoHintCountdown(seconds)}'
                  '${AppTexts.splitUndoHintTail}',
                  key: const Key('split_undo_hint'),
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
              ),
              TextButton(
                key: const Key('split_undo'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    RbSize.touchTarget,
                    RbSize.touchTarget,
                  ),
                  foregroundColor: colors.primary,
                  textStyle: text.small.copyWith(fontWeight: FontWeight.w700),
                ),
                onPressed: onUndo,
                child: const Text(AppTexts.splitUndo),
              ),
            ],
          ),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value:
                  (remaining.inMilliseconds /
                          AppConstants.undoWindow.inMilliseconds)
                      .clamp(0.0, 1.0),
              minHeight: space.xs / 2,
              color: colors.primary,
              backgroundColor: colors.hairline,
            ),
          ),
        ],
      ),
    );
  }
}

/// Daftar ringkasan: judul tiap tugas yang baru dibuat dengan tanggal dan
/// jam di bawahnya, dipisah garis. Lebih dari [SplitAppliedView.maxAllRows]
/// bagian diringkas menjadi dua baris pertama dan "+n lainnya".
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

    return Container(
      key: const Key('split_applied_list'),
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.xs),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: RbRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < shown.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: colors.hairline),
            MergeSemantics(
              child: Padding(
                key: Key('split_applied_item_$i'),
                padding: EdgeInsets.symmetric(vertical: space.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      shown[i].title,
                      style: text.small.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: space.xs / 2),
                    Text(
                      _when(shown[i]),
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (more > 0) ...<Widget>[
            Divider(height: 1, color: colors.hairline),
            Padding(
              padding: EdgeInsets.symmetric(vertical: space.sm),
              child: Text(
                AppTexts.splitAppliedMore(more),
                key: const Key('split_applied_more'),
                style: text.caption.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// "Sel, 15 Des · 08.00 - 10.00"; hanya tanggal bila bagian tanpa jam.
  String _when(AppliedPart part) {
    final String date = TaskLabels.shortFormDate(part.date, now: now);
    final String? start = part.startTime;
    final String? end = part.endTime;
    if (start == null || end == null) {
      return date;
    }
    return AppTexts.splitAppliedWhen(
      date,
      '${TaskLabels.time(start)} - ${TaskLabels.time(end)}',
    );
  }
}
