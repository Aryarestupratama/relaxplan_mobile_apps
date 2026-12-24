import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/features/planner/ui/split_status_icon.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';

/// "AI belum bisa" (SCR-P17, mockup 17): isian tetap tersimpan; warna
/// netral. Ikon awan, judul dan pesan rata kiri, kartu "Tugas yang kamu
/// isi" dengan "Ubah", lalu "Coba lagi" dan "Atur jadwal sendiri" yang
/// menempel di bawah layar.
class SplitFailureView extends StatelessWidget {
  const SplitFailureView({
    required this.failure,
    required this.draft,
    required this.onRetry,
    required this.onEdit,
    required this.onManual,
    required this.now,
    super.key,
  });

  final SplitFailure failure;

  /// Isian yang gagal diproses; ringkasannya tampil di kartu.
  final SplitDraft draft;
  final VoidCallback onRetry;

  /// "Ubah": kembali ke formulir dengan isian utuh.
  final VoidCallback onEdit;

  /// "Atur jadwal sendiri".
  final VoidCallback onManual;

  /// Jam sistem (dari `clockProvider`); acuan hitung mundur "Coba lagi".
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime? retryAt = failure.retryAt;
    final Duration? dailyWait = failure.kind == SplitFailureKind.dailyLimit
        ? failure.retryAfter
        : null;

    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.only(
              start: space.xs + space.md,
              end: space.screenPadding,
              top: space.lg,
              bottom: space.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SplitStatusIcon(
                    icon: failure.kind == SplitFailureKind.offline
                        ? RbIcons.offline
                        : RbIcons.cloud,
                  ),
                ),
                SizedBox(height: space.md),
                Semantics(
                  header: true,
                  child: Text(AppTexts.splitFailedTitle, style: text.h2),
                ),
                SizedBox(height: space.xs),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    failure.message,
                    style: text.small.copyWith(color: colors.textSecondary),
                  ),
                ),
                if (dailyWait != null) ...<Widget>[
                  SizedBox(height: space.xs),
                  Text(
                    AppTexts.splitDailyBack(SplitLabels.wait(dailyWait)),
                    key: const Key('split_daily_back'),
                    style: text.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
                SizedBox(height: space.lg),
                // Kartu datar bertepi tipis, tanpa bayangan (mockup 17).
                Container(
                  key: const Key('split_input_card'),
                  padding: EdgeInsets.all(space.cardPadding),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.hairline),
                    borderRadius: RbRadius.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppTexts.splitInputTitle,
                        style: text.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: space.xs),
                      Text(
                        AppTexts.splitInputSummary(
                          draft.title,
                          SplitLabels.dateRange(
                            draft.startDate,
                            draft.deadline,
                          ),
                          SplitLabels.approx(draft.minutes),
                        ),
                        key: const Key('split_input_summary'),
                        style: text.small.copyWith(color: colors.primary),
                      ),
                      SizedBox(height: space.xs),
                      TextButton(
                        key: const Key('split_edit'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            RbSize.touchTarget,
                            RbSize.touchTarget,
                          ),
                          padding: EdgeInsets.zero,
                          alignment: AlignmentDirectional.centerStart,
                        ),
                        onPressed: onEdit,
                        child: Semantics(
                          label: AppTexts.splitEditInput,
                          excludeSemantics: true,
                          child: Text(
                            AppTexts.splitInputEdit,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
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
              if (failure.canRetry) ...<Widget>[
                if (retryAt == null)
                  FilledButton(
                    key: const Key('split_retry'),
                    onPressed: onRetry,
                    child: const Text(AppTexts.retry),
                  )
                else
                  // Batas per menit: tombol menunggu `Retry-After`; tidak ada
                  // percobaan ulang otomatis (RULE-P044).
                  CountdownBuilder(
                    until: retryAt,
                    now: now,
                    builder: (BuildContext context, Duration remaining) {
                      final bool waiting = remaining > Duration.zero;
                      final int seconds = (remaining.inMilliseconds / 1000)
                          .ceil();
                      return FilledButton(
                        key: const Key('split_retry'),
                        onPressed: waiting ? null : onRetry,
                        child: Text(
                          waiting
                              ? AppTexts.splitRetryIn(seconds)
                              : AppTexts.retry,
                        ),
                      );
                    },
                  ),
                SizedBox(height: space.sm),
              ],
              OutlinedButton(
                key: const Key('split_manual'),
                onPressed: onManual,
                child: const Text(AppTexts.splitManual),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
