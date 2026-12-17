import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/notes/data/study_tracker.dart';
import 'package:relaxplan/features/notes/state/study_tracker_providers.dart';
import 'package:relaxplan/features/notes/ui/study_task_row.dart';
import 'package:relaxplan/features/notes/ui/study_week_card.dart';
import 'package:relaxplan/features/notes/ui/tracker_labels.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Isi segmen Tracker di tab Catatan (FR-P031, mockup 24). Membaca data
/// lokal saja, jadi bekerja tanpa internet. Tanpa streak dan tanpa tanda untuk
/// hari terlewat.
class StudyTrackerView extends ConsumerWidget {
  const StudyTrackerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;
    final AsyncValue<StudyTracker> state = ref.watch(studyTrackerProvider);
    final StudyTracker? tracker = state.value;
    if (state.hasError) {
      return const EmptyState(
        icon: RbIcons.navNotes,
        title: AppTexts.noteErrorTitle,
        message: AppTexts.noteErrorBody,
      );
    }
    if (tracker == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        StudyWeekCard(tracker: tracker),
        SizedBox(height: space.md),
        Row(
          spacing: space.sm,
          children: <Widget>[
            Expanded(
              child: _StatTile(
                value: AppTexts.trackerNotesValue(tracker.noteCount),
                label: AppTexts.trackerNotesLabel,
              ),
            ),
            Expanded(
              child: _StatTile(
                value: TrackerLabels.duration(tracker.focusSeconds),
                label: AppTexts.trackerFocusLabel,
              ),
            ),
            Expanded(
              child: _StatTile(
                value: AppTexts.trackerTopicsValue(tracker.topicCount),
                label: AppTexts.trackerTopicsLabel,
              ),
            ),
          ],
        ),
        SizedBox(height: space.sectionGap),
        Semantics(
          header: true,
          child: Text(AppTexts.trackerPerTask, style: text.h3),
        ),
        SizedBox(height: space.sm),
        if (tracker.tasks.isEmpty)
          Text(
            AppTexts.trackerPerTaskEmpty,
            style: text.small.copyWith(color: context.rbColors.textSecondary),
          )
        else
          for (final StudyTaskProgress t in tracker.tasks) ...<Widget>[
            StudyTaskRow(
              key: ValueKey<String>(t.taskId),
              progress: t,
            ),
            SizedBox(height: space.sm),
          ],
        if (tracker.recentTopics.isNotEmpty) ...<Widget>[
          SizedBox(height: space.sectionGap),
          Semantics(
            header: true,
            child: Text(AppTexts.trackerRecentTopics, style: text.h3),
          ),
          SizedBox(height: space.sm),
          Wrap(
            spacing: space.sm,
            runSpacing: space.sm,
            children: <Widget>[
              for (final String topic in tracker.recentTopics)
                _TopicChip(label: topic),
            ],
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return Semantics(
      container: true,
      label: '$value, $label',
      excludeSemantics: true,
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(value, style: text.body.copyWith(fontWeight: FontWeight.w700)),
            SizedBox(height: space.xs),
            Text(
              label,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip topik terakhir (mockup 35): pil putih bertepi tipis, hanya penanda.
class _TopicChip extends StatelessWidget {
  const _TopicChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: RbSize.chipHeight),
        padding: EdgeInsets.symmetric(
          horizontal: space.md,
          vertical: space.xs,
        ),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: RbRadius.pill,
          border: Border.all(
            color: colors.border,
            width: RbSize.borderWidth,
          ),
        ),
        child: Text(
          label,
          style: context.rbText.small.copyWith(color: colors.primary),
        ),
      ),
    );
  }
}
