import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';

/// Pemilih cepat "Minggu | Bulan" di atas Jadwal (mockup 13). Daftar tugas
/// tetap dipilih lewat "Pilih tampilan".
class ScheduleViewSwitch extends StatelessWidget {
  const ScheduleViewSwitch({super.key, required this.current});

  final ScheduleView current;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: RbSize.scheduleSwitchWidth),
      child: IntrinsicWidth(
        child: AppSegmentedControl<ScheduleView>(
          segments: const <AppSegment<ScheduleView>>[
            AppSegment<ScheduleView>(
              value: ScheduleView.week,
              label: AppTexts.viewWeekLabel,
            ),
            AppSegment<ScheduleView>(
              value: ScheduleView.month,
              label: AppTexts.viewMonthLabel,
            ),
          ],
          selected: current,
          onChanged: (ScheduleView view) {
            if (view != current) {
              context.replace(AppRoutes.tasksPath(view: view.query));
            }
          },
        ),
      ),
    );
  }
}
