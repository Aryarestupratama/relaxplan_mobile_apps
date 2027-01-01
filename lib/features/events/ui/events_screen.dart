import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/events/ui/event_delete.dart';
import 'package:relaxplan/features/events/ui/event_form_sheet.dart';
import 'package:relaxplan/features/events/ui/event_list_row.dart';
import 'package:relaxplan/features/inbox/ui/notification_swipe.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Daftar pengingat acara "Acara saya" (FR-P055): "Akan datang" dan
/// "Sudah lewat"; geser baris ke kiri untuk menghapus.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  /// Baris yang sedang terbuka (hanya satu sekaligus).
  String? _revealed;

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
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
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

    String whenLabel(String date, String? time) {
      final String year = date.substring(0, 4);
      final String day = date == today
          ? AppTexts.eventsToday
          : year == today.substring(0, 4)
          ? TaskLabels.dayShort(date)
          : '${TaskLabels.dayShort(date)} $year';
      return '$day, '
          '${time == null ? AppTexts.eventAllDay : TaskLabels.time(time)}';
    }

    Widget row(EventReminder event, {bool isPast = false}) {
      final String date = shown[event.id]!;
      final String? time = event.startsAt;
      return NotificationSwipe(
        key: ValueKey<String>('swipe_${event.id}'),
        revealed: _revealed == event.id,
        onRevealedChanged: (bool open) =>
            setState(() => _revealed = open ? event.id : null),
        onDelete: () => unawaited(
          confirmAndDeleteEvent(context, ref, event, occurrence: date),
        ),
        deleteSemantics: AppTexts.eventDeleteSemantics(event.title),
        deleteKey: Key('event_swipe_delete_${event.id}'),
        hint: AppTexts.eventsSwipeHint,
        flat: true,
        deleteBackground: colors.danger,
        deleteColor: colors.onPrimary,
        child: EventListRow(
          key: Key('event_${event.id}'),
          title: event.title,
          date: date,
          when: whenLabel(date, time),
          repeats: event.repeatRule != null,
          muted: isPast,
          onTap: () {
            if (_revealed != null) {
              setState(() => _revealed = null);
              return;
            }
            unawaited(
              EventFormSheet.show(context, event: event, occurrence: date),
            );
          },
        ),
      );
    }

    Widget section(String title) => Padding(
      padding: EdgeInsets.only(top: space.md, bottom: space.xs),
      child: Semantics(header: true, child: Text(title, style: text.caption)),
    );

    // Satu kartu per bagian; baris dipisah garis tipis.
    Widget group(List<EventReminder> items, {bool isPast = false}) =>
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: RbRadius.bubble,
            boxShadow: isPast ? null : RbShadow.card(colors),
          ),
          child: Material(
            color: isPast ? colors.card.withValues(alpha: 0.7) : colors.card,
            borderRadius: RbRadius.bubble,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                for (final (int i, EventReminder event) in items.indexed) ...[
                  if (i > 0)
                    Divider(height: 1, thickness: 1, color: colors.hairline),
                  row(event, isPast: isPast),
                ],
              ],
            ),
          ),
        );

    void create() => unawaited(EventFormSheet.show(context));

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                tooltip: AppTexts.back,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(RbIcons.back, color: colors.primary),
              )
            : null,
        titleSpacing: Navigator.of(context).canPop() ? 0 : null,
        centerTitle: false,
        title: Semantics(
          header: true,
          child: Text(AppTexts.eventsTitle, style: text.h2),
        ),
        actions: <Widget>[
          IconButton(
            key: const Key('event_new'),
            tooltip: AppTexts.eventNew,
            onPressed: create,
            icon: Icon(RbIcons.add, color: colors.primary),
          ),
        ],
      ),
      body: SafeArea(
        child: events.isLoading && !events.hasValue
            ? const Center(child: CircularProgressIndicator())
            : all.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  child: EmptyState(
                    icon: RbIcons.calendar,
                    iconBackground: colors.soft,
                    titleStyle: text.h3,
                    title: AppTexts.eventsEmptyTitle,
                    message: AppTexts.eventsEmptyMessage,
                    actionLabel: AppTexts.eventsCreate,
                    onAction: create,
                  ),
                ),
              )
            : ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  if (upcoming.isNotEmpty) section(AppTexts.eventsUpcoming),
                  if (upcoming.isNotEmpty) group(upcoming),
                  if (past.isNotEmpty) section(AppTexts.eventsPast),
                  if (past.isNotEmpty) group(past, isPast: true),
                ],
              ),
      ),
    );
  }
}
