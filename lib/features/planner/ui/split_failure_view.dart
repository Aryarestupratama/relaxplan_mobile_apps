import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';

/// "AI belum bisa" (SCR-P17): isian tetap tersimpan; warna netral.
class SplitFailureView extends StatelessWidget {
  const SplitFailureView({
    required this.failure,
    required this.onRetry,
    required this.onEdit,
    required this.onManual,
    super.key,
  });

  final SplitFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onEdit;

  /// "Atur jadwal sendiri".
  final VoidCallback onManual;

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
            SizedBox(height: space.xl),
            if (failure.canRetry) ...<Widget>[
              FilledButton(
                key: const Key('split_retry'),
                onPressed: onRetry,
                child: const Text(AppTexts.retry),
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
