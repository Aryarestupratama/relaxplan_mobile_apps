import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';

/// "AI belum bisa" (SCR-P17): isian tetap tersimpan; warna netral.
class SplitFailureView extends StatelessWidget {
  const SplitFailureView({
    required this.failure,
    required this.onRetry,
    required this.onEdit,
    required this.onManual,
    required this.now,
    super.key,
  });

  final SplitFailure failure;
  final VoidCallback onRetry;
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
                  color: colors.softLavender,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  failure.kind == SplitFailureKind.offline
                      ? RbIcons.offline
                      : RbIcons.ai,
                  size: RbSize.icon,
                  color: colors.primary,
                ),
              ),
            ),
            SizedBox(height: space.lg),
            Semantics(
              header: true,
              child: Text(
                AppTexts.splitFailedTitle,
                style: text.h2,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: space.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                failure.message,
                style: text.body,
                textAlign: TextAlign.center,
              ),
            ),
            if (dailyWait != null) ...<Widget>[
              SizedBox(height: space.xs),
              Text(
                AppTexts.splitDailyBack(SplitLabels.wait(dailyWait)),
                key: const Key('split_daily_back'),
                style: text.small,
                textAlign: TextAlign.center,
              ),
            ],
            SizedBox(height: space.xl),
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
            SizedBox(height: space.sm),
            TextButton(
              key: const Key('split_edit'),
              onPressed: onEdit,
              child: const Text(AppTexts.splitEditInput),
            ),
          ],
        ),
      ),
    );
  }
}
