import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/state/plan_title_provider.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tugas pada layar Fokus berjalan (mockup 18): kartu beraksen navy di kiri
/// berisi "Tugas saat ini", judul tugas, judul rencana AI bila ada, dan
/// pensil yang membuka Detail tugas (sesi tetap berjalan). Tersembunyi bila
/// sesi tidak terikat tugas atau tugasnya sudah dihapus.
class FocusCurrentTaskCard extends ConsumerWidget {
  const FocusCurrentTaskCard({super.key, required this.taskId});

  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? id = taskId;
    final Task? task = id == null
        ? null
        : ref.watch(taskByIdProvider(id)).value;
    if (task == null) {
      return const SizedBox.shrink();
    }
    final String? planId = task.planId;
    final String? plan = planId == null
        ? null
        : ref.watch(planTitleProvider(planId)).value;

    return ClipRRect(
      borderRadius: RbRadius.card,
      child: Stack(
        children: <Widget>[
          SurfaceCard(
            child: Row(
              children: <Widget>[
                SizedBox(width: space.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AppTexts.focusCurrentTaskLabel.toUpperCase(),
                        style: text.caption.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        task.title,
                        style: text.h3,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (plan != null)
                        Text(
                          plan,
                          style: text.small.copyWith(
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('focus_current_task_edit'),
                  tooltip: AppTexts.focusOpenTask,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: () async {
                    await context.push(AppRoutes.taskDetailPath(task.id));
                  },
                  icon: Icon(RbIcons.edit, color: colors.primary),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: RbSize.focusTaskAccent,
            child: ColoredBox(color: colors.primary),
          ),
        ],
      ),
    );
  }
}
