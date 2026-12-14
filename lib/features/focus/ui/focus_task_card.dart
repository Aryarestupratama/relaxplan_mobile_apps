import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/planner/state/plan_title_provider.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_meta_chips.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tugas yang diikat ke sesi fokus (FR-P023, opsional; mockup 17): kotak
/// ikon kategori, "Tugas yang dikerjakan", judul, judul rencana AI bila
/// ada, chip prioritas, dan "Ganti" di kanan. Bila [onPick] ada, kartu
/// dapat memilih atau mengganti tugas (layar siap mulai); tanpa itu kartu
/// hanya menampilkan tugas dan tersembunyi bila tidak ada tugas. Tugas yang
/// sudah dihapus dianggap tidak ada.
class FocusTaskCard extends ConsumerWidget {
  const FocusTaskCard({super.key, required this.taskId, this.onPick});

  final String? taskId;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? id = taskId;
    final Task? task = id == null
        ? null
        : ref.watch(taskByIdProvider(id)).value;
    final VoidCallback? pick = onPick;
    if (task == null && pick == null) {
      return const SizedBox.shrink();
    }
    // Teks sistem besar: tombol pindah ke bawah teks supaya kolom teks tidak
    // terhimpit di sebelahnya (RULE-P055, teks utuh pada 200%).
    final bool stacked = MediaQuery.textScalerOf(context).scale(10) > 13;

    return SurfaceCard(
      child: Row(
        children: <Widget>[
          _IconBox(task: task),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppTexts.focusTaskLabel,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
                Text(
                  task?.title ?? AppTexts.focusNoTask,
                  style: text.h3,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task != null) _TaskDetails(task: task),
                if (pick != null && stacked) _pickButton(task, pick),
              ],
            ),
          ),
          if (pick != null && !stacked) _pickButton(task, pick),
        ],
      ),
    );
  }
}

Widget _pickButton(Task? task, VoidCallback pick) {
  return TextButton(
    key: const Key('focus_pick_task_button'),
    onPressed: pick,
    child: Text(
      task == null ? AppTexts.focusPickTask : AppTexts.focusSwapTask,
    ),
  );
}

/// Kotak pastel berikon kategori tugas (ikon umum bila tanpa tugas atau
/// kategori).
class _IconBox extends ConsumerWidget {
  const _IconBox({required this.task});

  final Task? task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final Task? current = task;
    final String? categoryId = current?.categoryId;
    final Category? category = categoryId == null
        ? null
        : ref.watch(categoryMapProvider)[categoryId];

    return Container(
      width: RbSize.focusTaskIconBox,
      height: RbSize.focusTaskIconBox,
      decoration: BoxDecoration(
        color: category == null
            ? colors.surfaceAlt
            : colors.categoryBackground(category.colorKey),
        borderRadius: RbRadius.card,
      ),
      child: Icon(
        category == null
            ? RbIcons.uncategorized
            : RbIcons.category(category.iconKey),
        size: RbSize.icon,
        color: colors.primary,
      ),
    );
  }
}

/// Judul rencana AI (bila ada) dan chip prioritas di bawah judul tugas.
class _TaskDetails extends ConsumerWidget {
  const _TaskDetails({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? planId = task.planId;
    final String? plan = planId == null
        ? null
        : ref.watch(planTitleProvider(planId)).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (plan != null)
          Text(
            plan,
            style: text.small.copyWith(color: colors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        SizedBox(height: space.xs),
        AppChip(
          label: TaskLabels.priority(task.priority),
          icon: RbIcons.flag,
          background: TaskMetaChips.priorityBackground(colors, task.priority),
          dense: true,
        ),
      ],
    );
  }
}
