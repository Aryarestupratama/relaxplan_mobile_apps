import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
import 'package:relaxplan/features/schedule/state/month_model.dart';
import 'package:relaxplan/features/schedule/state/schedule_providers.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/day_title_row.dart';
import 'package:relaxplan/features/schedule/ui/month_day_list.dart';
import 'package:relaxplan/features/schedule/ui/month_picker_button.dart';
import 'package:relaxplan/features/schedule/ui/schedule_app_bar.dart';
import 'package:relaxplan/features/schedule/ui/schedule_labels.dart';
import 'package:relaxplan/features/schedule/ui/schedule_search_field.dart';
import 'package:relaxplan/features/schedule/ui/schedule_view_switch.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/month_grid.dart';
import 'package:relaxplan/shared/widgets/week_strip.dart';

/// Jadwal: bulan (SCR-P25, FR-P021; mockup 19). Kolom cari, lalu bulan dan "Minggu | Bulan"
/// di satu baris, kisi tanggal (geser mendatar untuk ganti
/// bulan; judul bulan membuka pemilih tanggal), lalu judul dengan jumlah
/// tugas dan daftar tugas hari terpilih. Hari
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

    final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final List<EventReminder> events =
        ref.watch(eventRemindersProvider).value ?? const <EventReminder>[];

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
                    label: ScheduleLabels.monthTitle(month.month),
                    onPressed: () => unawaited(_pickDate(month.selected)),
                  ),
                  const ScheduleViewSwitch(current: ScheduleView.month),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: space.sm),
              // Geser mendatar mengganti bulan; TalkBack lewat aksi khusus.
              child: Semantics(
                customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
                  const CustomSemanticsAction(
                    label: AppTexts.monthPrevious,
                  ): () =>
                      _shiftMonth(month.selected, today, -1),
                  const CustomSemanticsAction(label: AppTexts.monthNext): () =>
                      _shiftMonth(month.selected, today, 1),
                },
                child: GestureDetector(
                  key: const Key('month_swipe'),
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onHorizontalDragEnd: (DragEndDetails details) {
                    final double velocity = details.primaryVelocity ?? 0;
                    if (velocity != 0) {
                      _shiftMonth(month.selected, today, velocity < 0 ? 1 : -1);
                    }
                  },
                  child: MonthGrid(
                    weekdayLabels: _weekdayLabels(month),
                    weeks: _gridWeeks(month, today, tasks, categories, events),
                    onSelected: (int week, int day) =>
                        _select(month.weeks[week][day].date),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
              child: Divider(color: context.rbColors.hairline),
            ),
            DayTitleRow(
              todayKey: const Key('month_today'),
              selected: month.selected,
              countLabel: AppTexts.scheduleTaskCount(
                month.agenda.blocks.length +
                    month.agenda.untimed.length +
                    eventsOn(events, month.agenda.date).length,
              ),
              showToday:
                  FloatingTime.formatDate(month.selected) !=
                  FloatingTime.formatDate(today),
              onToday: () => setState(() => _picked = null),
            ),
            MonthDayList(
              agenda: month.agenda,
              events: eventsOn(events, month.agenda.date),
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

  List<List<MonthGridDay?>> _gridWeeks(
    MonthData month,
    DateTime today,
    List<Task> tasks,
    Map<String, Category> categories,
    List<EventReminder> events,
  ) {
    final colors = context.rbColors;
    final String todayText = FloatingTime.formatDate(today);
    final String selectedText = FloatingTime.formatDate(month.selected);

    Color dotColor(Task task) {
      final Category? cat = categories[task.categoryId];
      return cat == null ? colors.primary : colors.categoryDot(cat.colorKey);
    }

    MonthGridDay cell(MonthDay day) {
      final bool hasEvent = eventsOn(events, day.dateText).isNotEmpty;
      final String label = ScheduleLabels.daySemantics(
        day.date,
        day.taskCount,
        hasConflict: day.hasConflict,
      );
      return MonthGridDay(
        dayNumber: '${day.date.day}',
        taskCount: day.taskCount,
        isToday: day.dateText == todayText,
        isSelected: day.dateText == selectedText,
        hasConflict: day.hasConflict,
        hasEvent: hasEvent,
        semanticsLabel: hasEvent
            ? '$label, ${AppTexts.scheduleDayEvent}'
            : label,
        dotColors: <Color>[
          for (final Task task
              in tasks
                  .where((Task t) => t.dueDate == day.dateText)
                  .take(WeekStrip.maxDots))
            dotColor(task),
        ],
      );
    }

    // Sel bulan lain hanya tampil di awal kisi; di akhir dikosongkan.
    return <List<MonthGridDay?>>[
      for (final List<MonthDay> week in month.weeks)
        <MonthGridDay?>[
          for (final MonthDay day in week)
            if (day.inMonth)
              cell(day)
            else if (day.date.isBefore(month.month))
              MonthGridDay(
                dayNumber: '${day.date.day}',
                taskCount: 0,
                isToday: false,
                isSelected: false,
                hasConflict: false,
                semanticsLabel: '',
                isOutside: true,
              )
            else
              null,
        ],
    ];
  }
}
