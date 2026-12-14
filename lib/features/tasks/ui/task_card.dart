import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_meta_chips.dart';
import 'package:relaxplan/features/tasks/ui/task_overdue_row.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu tugas (CMP-P03): kotak centang, judul maksimal 2 baris, baris
/// meta (kategori, prioritas, tenggat, estimasi, status, hitungan subtugas),
/// dan bilah progres tipis bila tugas punya subtugas (FR-P005). Tugas
/// terlambat ditandai dengan ikon, teks `warning`, dan tautan "Geser
/// jadwal?" (bukan merah; RULE-P052).
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.category,
    required this.clock,
    required this.now,
    required this.onToggleDone,
    required this.onOpen,
    required this.onReschedule,
    this.subtaskProgress,
    this.todayContext = false,
  });

  final Task task;

  /// Kategori tugas; null menampilkan "Tanpa kategori".
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onToggleDone;
  final VoidCallback onOpen;
  final VoidCallback onReschedule;

  /// Kemajuan subtugas; null atau kosong berarti tidak ada subtugas.
  final SubtaskProgress? subtaskProgress;

  /// Tampilan ringkas untuk daftar "Tugas hari ini" di Beranda: tenggat
  /// hari ini tanpa kata "Hari ini," di depan jam, dan penanda terlambat
  /// tanpa tanggal (mockup B).
  final bool todayContext;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool isDone = task.status == TaskStatus.done;
    final SubtaskProgress? progress = subtaskProgress;

    final TextStyle titleStyle = isDone
        ? text.h3.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.h3;

    return SurfaceCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              TaskCheckbox(
                checked: isDone,
                label: isDone
                    ? AppTexts.markNotDone(task.title)
                    : AppTexts.markDone(task.title),
                onChanged: onToggleDone,
              ),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: RbSize.touchTarget + space.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TaskMetaChips(
                  task: task,
                  category: category,
                  clock: clock,
                  now: now,
                  subtaskProgress: progress,
                  todayContext: todayContext,
                ),
                TaskOverdueRow(
                  task: task,
                  clock: clock,
                  now: now,
                  onReschedule: onReschedule,
                  todayContext: todayContext,
                ),
                if (progress != null && !progress.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: space.sm),
                    child: ProgressBar(
                      value: progress.fraction,
                      semanticsLabel: AppTexts.subtaskProgressLabel(
                        progress.done,
                        progress.total,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
