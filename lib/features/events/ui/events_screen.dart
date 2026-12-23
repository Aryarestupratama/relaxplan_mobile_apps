import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/events/ui/event_form_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Daftar pengingat acara (FR-P055). Tampilan fungsional; desain final
/// menunggu mockup.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  /// Kemunculan pertama pada atau sesudah [today]; bila tidak ada, tanggal
  /// awal.
  static String _shownDate(EventReminder event, String today) {
    final RepeatRule? rule = RepeatRule.parse(event.repeatRule);
    final DateTime? start = FloatingTime.parseDate(event.startsOn);
    if (rule == null || start == null) {
      return event.startsOn;
    }
    for (final DateTime date in rule.occurrences(start)) {
      final String day = FloatingTime.formatDate(date);
      if (day.compareTo(today) >= 0) {
        return day;
      }
    }
    return event.startsOn;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;
    final text = context.rbText;
    final DateTime now = ref.watch(clockProvider)();
    final String today = FloatingTime.formatDate(now);
    final AsyncValue<List<EventReminder>> events = ref.watch(
      eventRemindersProvider,
    );
    final List<EventReminder> all = events.value ?? <EventReminder>[];
    // Seri ditampilkan pada kemunculan berikutnya, bukan tanggal awalnya.
    final Map<String, String> shown = <String, String>{
      for (final EventReminder e in all) e.id: _shownDate(e, today),
    };
    final List<EventReminder> upcoming = <EventReminder>[
      for (final EventReminder e in all)
        if (shown[e.id]!.compareTo(today) >= 0) e,
    ]..sort((a, b) => shown[a.id]!.compareTo(shown[b.id]!));
    final List<EventReminder> past = <EventReminder>[
      for (final EventReminder e in all.reversed)
        if (shown[e.id]!.compareTo(today) < 0) e,
    ];

    Widget card(EventReminder event) {
      final String? time = event.startsAt;
      final String when =
          '${TaskLabels.formDate(shown[event.id]!, now: now)} \u00b7 '
          '${time == null ? AppTexts.eventAllDay : TaskLabels.time(time)}';
      return Padding(
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: SurfaceCard(
          key: Key('event_${event.id}'),
          onTap: () => unawaited(
            EventFormSheet.show(
              context,
              event: event,
              occurrence: shown[event.id],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(event.title, style: text.h3),
              Text(when, style: text.small),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppTexts.eventsTitle)),
      floatingActionButton: FloatingActionButton(
        key: const Key('event_new'),
        tooltip: AppTexts.eventNew,
        onPressed: () => unawaited(EventFormSheet.show(context)),
        child: const Icon(RbIcons.add),
      ),
      body: SafeArea(
        child: events.isLoading && !events.hasValue
            ? const Center(child: CircularProgressIndicator())
            : all.isEmpty
            ? const Center(
                child: EmptyState(
                  icon: RbIcons.calendar,
                  title: AppTexts.eventsEmptyTitle,
                  message: AppTexts.eventsEmptyMessage,
                ),
              )
            : ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  for (final EventReminder event in upcoming) card(event),
                  if (past.isNotEmpty) ...<Widget>[
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: space.sm),
                      child: Text(AppTexts.eventsPast, style: text.h3),
                    ),
                    for (final EventReminder event in past) card(event),
                  ],
                ],
              ),
      ),
    );
  }
}
