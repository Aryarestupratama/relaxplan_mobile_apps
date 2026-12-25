import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/schedule/state/day_events.dart';
import 'package:relaxplan/features/schedule/state/schedule_providers.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/week_model.dart';
import 'package:relaxplan/features/schedule/ui/day_agenda_view.dart';
import 'package:relaxplan/features/schedule/ui/month_picker_button.dart';
import 'package:relaxplan/features/schedule/ui/schedule_app_bar.dart';
import 'package:relaxplan/features/schedule/ui/schedule_labels.dart';
import 'package:relaxplan/features/schedule/ui/schedule_search_field.dart';
import 'package:relaxplan/features/schedule/ui/schedule_view_switch.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/week_strip.dart';

/// Jadwal: minggu (SCR-P24, FR-P021; mockup 18). Bar atas berisi "Acara saya",
/// "Pilih tampilan", dan lonceng; di bawahnya kolom cari, bulan dan "Minggu | Bulan",
/// strip tujuh tanggal (geser untuk ganti minggu), dan agenda hari terpilih.
/// Hari terpilih bermula pada "hari ini" menurut `DayClock` (RULE-P033).
/// Semua data dari basis data lokal, jadi layar bekerja tanpa internet
/// (FR-P019).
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

  Future<void> _pickDate(DateTime selected) async {
    final DateTime first = DateTime(AppConstants.datePickerFirstYear);
    final DateTime last = DateTime(AppConstants.datePickerLastYear, 12, 31);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: selected.isBefore(first) ? selected : first,
      lastDate: selected.isAfter(last) ? selected : last,
    );
    if (picked != null && mounted) {
      _select(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final DateTime today = _today();
    final DateTime selected = _picked ?? today;
    final AsyncValue<WeekData> data = ref.watch(weekDataProvider(selected));

    final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final List<EventReminder> events =
        ref.watch(eventRemindersProvider).value ?? const <EventReminder>[];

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
        data: (WeekData week) {
          final bool isToday =
              FloatingTime.formatDate(week.selected) ==
              FloatingTime.formatDate(today);
          // Seluruh layar menggulir, jadi teks besar tidak meluap.
          return ListView(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  space.screenPadding,
                  space.xs,
                  space.screenPadding,
                  0,
                ),
                child: const ScheduleSearchField(),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: space.screenPadding,
                  vertical: space.xs,
                ),
                // Wrap: pada teks 200% pemilih turun ke baris berikutnya.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: space.xs,
                  children: <Widget>[
                    MonthPickerButton(
                      label: ScheduleLabels.monthTitle(week.selected),
                      onPressed: () => unawaited(_pickDate(week.selected)),
                    ),
                    const ScheduleViewSwitch(current: ScheduleView.week),
                  ],
                ),
              ),
              WeekStrip(
                weekStart: week.days.first.date,
                days: _stripDays(week, today, tasks, categories),
                onSelected: (int index) => _select(week.days[index].date),
                onPrevious: () =>
                    _select(FloatingTime.addDays(week.selected, -7)),
                onNext: () => _select(FloatingTime.addDays(week.selected, 7)),
              ),
              DayAgendaView(
                embedded: true,
                agenda: week.agenda,
                events: eventsOn(events, week.agenda.date),
                isToday: isToday,
                onToday: isToday ? null : () => setState(() => _picked = null),
              ),
            ],
          );
        },
      ),
    );
  }

  List<WeekStripDay> _stripDays(
    WeekData week,
    DateTime today,
    List<Task> tasks,
    Map<String, Category> categories,
  ) {
    final colors = context.rbColors;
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
          dotColors: <Color>[
            for (final Task task
                in tasks
                    .where((Task t) => t.dueDate == day.dateText)
                    .take(WeekStrip.maxDots))
              categories[task.categoryId] == null
                  ? colors.primary
                  : colors.categoryDot(categories[task.categoryId]!.colorKey),
          ],
        ),
    ];
  }
}
