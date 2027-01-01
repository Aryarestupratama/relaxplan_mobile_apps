import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/features/planner/state/plan_title_provider.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Tugas yang diikat ke sesi fokus (FR-P023, opsional; mockup 22) dalam kartu putih: judul,
/// judul rencana AI bila ada, dan "Ganti" tebal di kanan. Bila [onPick] ada,
/// baris ini dapat memilih atau mengganti tugas (layar siap mulai); tanpa itu
/// baris tersembunyi bila tidak ada tugas. Tugas yang sudah dihapus dianggap
/// tidak ada.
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
    final String? planId = task?.planId;
    final String? plan = planId == null
        ? null
        : ref.watch(planTitleProvider(planId)).value;
    // Teks sistem besar: tombol pindah ke bawah teks supaya kolom teks tidak
    // terhimpit di sebelahnya (RULE-P055, teks utuh pada 200%).
    final bool stacked = MediaQuery.textScalerOf(context).scale(10) > 13;

    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          task?.title ?? AppTexts.focusNoTask,
          style: text.body.copyWith(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (plan != null)
          Text(
            plan,
            style: text.small.copyWith(color: colors.textSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        if (pick != null && stacked) _pickButton(context, task, pick),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: RbRadius.group,
        boxShadow: RbShadow.card(colors),
      ),
      padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.md),
      child: Row(
        children: <Widget>[
          Expanded(child: details),
          if (pick != null && !stacked) ...<Widget>[
            SizedBox(width: space.sm),
            _pickButton(context, task, pick),
          ],
        ],
      ),
    );
  }
}

Widget _pickButton(BuildContext context, Task? task, VoidCallback pick) {
  return TextButton(
    key: const Key('focus_pick_task_button'),
    style: TextButton.styleFrom(
      backgroundColor: context.rbColors.surfaceAlt,
      foregroundColor: context.rbColors.primary,
      shape: const StadiumBorder(),
    ),
    onPressed: pick,
    child: Text(
      task == null ? AppTexts.focusPickTask : AppTexts.focusSwapTask,
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
  );
}
