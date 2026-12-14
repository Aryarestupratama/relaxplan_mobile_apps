import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/schedule/state/month_model.dart';
import 'package:relaxplan/features/schedule/state/schedule_providers.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/day_agenda_view.dart';
import 'package:relaxplan/features/schedule/ui/day_title_row.dart';
import 'package:relaxplan/features/schedule/ui/period_navigator.dart';
import 'package:relaxplan/features/schedule/ui/schedule_app_bar.dart';
import 'package:relaxplan/features/schedule/ui/schedule_labels.dart';
import 'package:relaxplan/features/schedule/ui/schedule_view_switch.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/month_grid.dart';

/// Jadwal: bulan (SCR-P25, FR-P021). Geser bulan, kisi tanggal dengan titik
/// penanda dan tanda bentrok, lalu judul dan agenda hari terpilih. Hari
/// terpilih bermula pada "hari ini" menurut `DayClock` (RULE-P033). Semua
/// data dari basis data lokal, jadi layar bekerja tanpa internet (FR-P019).
class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  /// Hari yang dipilih pengguna; null berarti mengikuti "hari ini".
  DateTime? _picked;

  DateTime _today() {
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    return FloatingTime.parseDate(clock.displayDate(now)) ??
        DateTime(now.year, now.month, now.day);
  }

  void _select(DateTime date) => setState(() => _picked = date);

  /// Pindah [delta] bulan: ke tanggal 1 bulan itu, atau ke "hari ini" bila
  /// bulan itu adalah bulan hari ini `[Assumption, OQ-P42]`.
  void _shiftMonth(DateTime selected, DateTime today, int delta) {
    final DateTime target = DateTime(selected.year, selected.month + delta, 1);
    final bool isTodayMonth =
        target.year == today.year && target.month == today.month;
    _select(isTodayMonth ? today : target);
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final DateTime today = _today();
    final DateTime selected = _picked ?? today;
    final AsyncValue<MonthData> data = ref.watch(monthDataProvider(selected));

    return Scaffold(
      appBar: buildScheduleAppBar(context, ScheduleView.month),
      body: data.when(
        // Data lokal tampil seketika; tanpa spinner penuh layar.
        loading: () => const SizedBox.shrink(),
        error: (Object error, StackTrace stackTrace) => Padding(
          padding: EdgeInsets.all(space.screenPadding),
          child: ErrorAlert(
            icon: RbIcons.errorField,
            message: AppTexts.errorGeneric,
            onRetry: () => ref.invalidate(tasksProvider),
          ),
        ),
        data: (MonthData month) => ListView(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
              child: const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ScheduleViewSwitch(current: ScheduleView.month),
              ),
            ),
            PeriodNavigator(
              label: ScheduleLabels.monthTitle(month.month),
              previousTooltip: AppTexts.monthPrevious,
              nextTooltip: AppTexts.monthNext,
              previousKey: const Key('month_previous'),
              nextKey: const Key('month_next'),
              onPrevious: () => _shiftMonth(month.selected, today, -1),
              onNext: () => _shiftMonth(month.selected, today, 1),
            ),
            MonthGrid(
              weekdayLabels: _weekdayLabels(month),
              weeks: _gridWeeks(month, today),
              onSelected: (int week, int day) =>
                  _select(month.weeks[week][day].date),
            ),
            DayTitleRow(
              todayKey: const Key('month_today'),
              selected: month.selected,
              showToday:
                  FloatingTime.formatDate(month.selected) !=
                  FloatingTime.formatDate(today),
              onToday: () => setState(() => _picked = null),
            ),
            DayAgendaView(
              agenda: month.agenda,
              embedded: true,
              isToday:
                  FloatingTime.formatDate(month.selected) ==
                  FloatingTime.formatDate(today),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _weekdayLabels(MonthData month) => <String>[
    for (final MonthDay day in month.weeks.first)
      ScheduleLabels.weekdayShort(day.date),
  ];

  List<List<MonthGridDay?>> _gridWeeks(MonthData month, DateTime today) {
    final String todayText = FloatingTime.formatDate(today);
    final String selectedText = FloatingTime.formatDate(month.selected);
    return <List<MonthGridDay?>>[
      for (final List<MonthDay> week in month.weeks)
        <MonthGridDay?>[
          for (final MonthDay day in week)
            day.inMonth
                ? MonthGridDay(
                    dayNumber: '${day.date.day}',
                    taskCount: day.taskCount,
                    isToday: day.dateText == todayText,
                    isSelected: day.dateText == selectedText,
                    hasConflict: day.hasConflict,
                    semanticsLabel: ScheduleLabels.daySemantics(
                      day.date,
                      day.taskCount,
                      hasConflict: day.hasConflict,
                    ),
                  )
                : null,
        ],
    ];
  }
}
