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
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';

/// Isi segmen Tracker di tab Catatan (FR-P031, mockup 35). Membaca data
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
    final colors = context.rbColors;
    final TextStyle section = text.small.copyWith(
      color: colors.text,
      fontWeight: FontWeight.w700,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SoftPanel(
          padding: EdgeInsets.all(space.lg),
          child: StudyWeekCard(tracker: tracker),
        ),
        SizedBox(height: space.md),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: space.sm,
            children: <Widget>[
              Expanded(
                child: _Stat(
                  value: '${tracker.noteCount}',
                  label: AppTexts.trackerNotesLabel,
                  background: colors.softMint,
                ),
              ),
              Expanded(
                child: _Stat(
                  value: TrackerLabels.duration(tracker.focusSeconds),
                  label: AppTexts.trackerFocusLabel,
                  background: colors.softSky,
                ),
              ),
              Expanded(
                child: _Stat(
                  value: '${tracker.topicCount}',
                  label: AppTexts.trackerTopicsLabel,
                  background: colors.softLavender,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: space.lg),
        Semantics(
          header: true,
          child: Text(AppTexts.trackerPerTask, style: section),
        ),
        SizedBox(height: space.sm),
        if (tracker.tasks.isEmpty)
          Text(
            AppTexts.trackerPerTaskEmpty,
            style: text.small.copyWith(color: colors.textSecondary),
          )
        else
          SoftPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final (int i, StudyTaskProgress t)
                    in tracker.tasks.indexed) ...<Widget>[
                  if (i > 0)
                    Divider(
                      height: RbSize.borderWidth,
                      thickness: RbSize.borderWidth,
                      color: colors.hairline,
                    ),
                  StudyTaskRow(key: ValueKey<String>(t.taskId), progress: t),
                ],
              ],
            ),
          ),
        if (tracker.recentTopics.isNotEmpty) ...<Widget>[
          SizedBox(height: space.lg),
          Semantics(
            header: true,
            child: Text(AppTexts.trackerRecentTopics, style: section),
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

/// Ubin ringkasan berlatar pastel: angka di atas, label di bawah.
class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.background,
  });

  final String value;
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    return Semantics(
      container: true,
      label: '$value, $label',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: RbSize.illustration),
        padding: EdgeInsets.all(space.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: RbRadius.group,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(value, style: text.h2),
            Text(
              label,
              style: text.caption.copyWith(color: context.rbColors.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip topik terakhir (mockup 35): pil putih berbayang, hanya penanda.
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
        padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.sm),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: RbRadius.pill,
          boxShadow: RbShadow.card(colors),
        ),
        child: Text(
          label,
          style: context.rbText.caption.copyWith(color: colors.primary),
        ),
      ),
    );
  }
}
