import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/schedule/state/schedule_providers.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/week_model.dart';
import 'package:relaxplan/features/schedule/ui/day_agenda_view.dart';
import 'package:relaxplan/features/schedule/ui/day_title_row.dart';
import 'package:relaxplan/features/schedule/ui/period_navigator.dart';
import 'package:relaxplan/features/schedule/ui/schedule_app_bar.dart';
import 'package:relaxplan/features/schedule/ui/schedule_labels.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/week_strip.dart';

/// Jadwal: minggu (SCR-P24, FR-P021). Bar atas berisi pencarian dan
/// "Pilih tampilan"; di bawahnya geser minggu, strip tujuh tanggal, dan
/// agenda hari terpilih. Hari terpilih bermula pada "hari ini" menurut
/// `DayClock` (RULE-P033). Semua data dari basis data lokal, jadi layar
/// bekerja tanpa internet (FR-P019).
class WeekScreen extends ConsumerStatefulWidget {
  const WeekScreen({super.key});

  @override
  ConsumerState<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends ConsumerState<WeekScreen> {
  /// Hari yang dipilih pengguna; null berarti mengikuti "hari ini".
  DateTime? _picked;

  DateTime _today() {
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    return FloatingTime.parseDate(clock.displayDate(now)) ??
        DateTime(now.year, now.month, now.day);
  }

  void _select(DateTime date) => setState(() => _picked = date);

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final DateTime today = _today();
    final DateTime selected = _picked ?? today;
    final AsyncValue<WeekData> data = ref.watch(weekDataProvider(selected));

    return Scaffold(
      appBar: buildScheduleAppBar(context, ScheduleView.week),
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
        data: (WeekData week) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PeriodNavigator(
              label: ScheduleLabels.weekRange(
                week.days.first.date,
                week.days.last.date,
              ),
              previousTooltip: AppTexts.weekPrevious,
              nextTooltip: AppTexts.weekNext,
              previousKey: const Key('week_previous'),
              nextKey: const Key('week_next'),
              onPrevious: () =>
                  _select(FloatingTime.addDays(week.selected, -7)),
              onNext: () => _select(FloatingTime.addDays(week.selected, 7)),
            ),
            WeekStrip(
              days: _stripDays(week, today),
              onSelected: (int index) => _select(week.days[index].date),
            ),
            DayTitleRow(
              todayKey: const Key('week_today'),
              selected: week.selected,
              showToday:
                  FloatingTime.formatDate(week.selected) !=
                  FloatingTime.formatDate(today),
              onToday: () => setState(() => _picked = null),
            ),
            Expanded(child: DayAgendaView(agenda: week.agenda)),
          ],
        ),
      ),
    );
  }

  List<WeekStripDay> _stripDays(WeekData week, DateTime today) {
    final String todayText = FloatingTime.formatDate(today);
    final String selectedText = FloatingTime.formatDate(week.selected);
    return <WeekStripDay>[
      for (final WeekDay day in week.days)
        WeekStripDay(
          weekdayLabel: ScheduleLabels.weekdayShort(day.date),
          dayNumber: '${day.date.day}',
          taskCount: day.taskCount,
          isToday: day.dateText == todayText,
          isSelected: day.dateText == selectedText,
          semanticsLabel: ScheduleLabels.daySemantics(day.date, day.taskCount),
        ),
    ];
  }
}
