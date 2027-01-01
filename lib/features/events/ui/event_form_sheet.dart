import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/events/data/event_series.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/events/ui/event_delete.dart';
import 'package:relaxplan/features/events/ui/event_form_fields.dart';
import 'package:relaxplan/features/events/ui/event_repeat_sheet.dart';
import 'package:relaxplan/features/events/ui/series_scope_dialog.dart';
import 'package:relaxplan/features/tasks/ui/repeat_field.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';
import 'package:relaxplan/shared/widgets/time_wheel_dialog.dart';

/// Layar penuh tambah atau ubah acara (mockup "Acara baru").
abstract final class EventFormSheet {
  /// [occurrence] adalah kemunculan yang dibuka dari daftar (acara berulang).
  static Future<void> show(
    BuildContext context, {
    EventReminder? event,
    String? occurrence,
  }) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _EventForm(event: event, occurrence: occurrence),
      ),
    );
  }
}

class _EventForm extends ConsumerStatefulWidget {
  const _EventForm({this.event, this.occurrence});

  final EventReminder? event;
  final String? occurrence;

  @override
  ConsumerState<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends ConsumerState<_EventForm> {
  static const List<int> _timedChoices = <int>[0, 30, 60, 1440];
  static const List<int> _allDayChoices = <int>[0, 1440, 4320];

  late final TextEditingController _title = TextEditingController(
    text: widget.event?.title,
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.event?.note,
  );
  late final String _initialDate =
      widget.occurrence ??
      widget.event?.startsOn ??
      FloatingTime.formatDate(ref.read(clockProvider)());
  late String _date = _initialDate;
  late String? _time = widget.event?.startsAt;
  late bool _allDay = widget.event != null && widget.event?.startsAt == null;
  late Set<int> _offsets = _initialOffsets();
  late RepeatRule? _repeat = RepeatRule.parse(widget.event?.repeatRule);

  /// Aturan tersimpan hanya ditimpa bila pengguna mengubahnya.
  bool _repeatDirty = false;
  String? _repeatError;
  String? _titleError;
  String? _formError;
  bool _busy = false;

  /// Acara berulang yang dibuka pada kemunculan setelah yang pertama.
  bool get _midSeries {
    final EventReminder? event = widget.event;
    return event != null &&
        RepeatRule.parse(event.repeatRule) != null &&
        _initialDate.compareTo(event.startsOn) > 0;
  }

  Set<int> _defaults() => <int>{
    ..._allDay
        ? AppConstants.eventAllDayOffsets
        : AppConstants.eventTimedOffsets,
  };

  Set<int> _initialOffsets() {
    final String? own = widget.event?.reminderOffsets;
    if (own == null) {
      return _defaults();
    }
    return <int>{for (final String part in own.split(',')) ?int.tryParse(part)};
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime initial =
        FloatingTime.parseDate(_date) ?? ref.read(clockProvider)();
    final DateTime first = DateTime(AppConstants.datePickerFirstYear);
    final DateTime last = DateTime(AppConstants.datePickerLastYear, 12, 31);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (picked != null && mounted) {
      setState(() => _date = FloatingTime.formatDate(picked));
    }
  }

  Future<void> _pickTime() async {
    final ({int hour, int minute})? current = FloatingTime.parseTime(_time);
    final TimeOfDay? picked = await showTimeWheel(
      context: context,
      initialTime: current == null
          ? TimeOfDay.fromDateTime(ref.read(clockProvider)())
          : TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked != null && mounted) {
      setState(() {
        _time = FloatingTime.formatTime(picked.hour, picked.minute);
        _formError = null;
      });
    }
  }

  /// Ganti berjam dan seharian mengembalikan selisih ke bawaannya.
  void _setAllDay(bool value) {
    setState(() {
      _allDay = value;
      _offsets = _defaults();
      _formError = null;
    });
  }

  void _toggle(int offset) {
    setState(() {
      if (!_offsets.remove(offset)) {
        _offsets.add(offset);
      }
      _formError = null;
    });
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final String? time = _allDay ? null : _time;
    setState(() {
      _titleError = title.isEmpty
          ? AppTexts.eventTitleRequired
          : title.runes.length > AppConstants.fallbackTitleMaxChars
          ? AppTexts.errorTitleTooLong(AppConstants.fallbackTitleMaxChars)
          : null;
      _formError = !_allDay && time == null
          ? AppTexts.eventTimeRequired
          : _offsets.isEmpty
          ? AppTexts.eventReminderRequired
          : null;
      _repeatError = RepeatField.endsBeforeStart(_repeat, _date)
          ? AppTexts.repeatEndBeforeStart
          : null;
    });
    if (_titleError != null || _formError != null || _repeatError != null) {
      return;
    }
    final Set<int> defaults = _defaults();
    final bool isDefault =
        _offsets.length == defaults.length && _offsets.containsAll(defaults);
    final String? offsets = isDefault
        ? null
        : (_offsets.toList()..sort((a, b) => b.compareTo(a))).join(',');
    final EventReminder? event = widget.event;
    final bool midSeries = _midSeries;
    final bool moved = _date != _initialDate;
    SeriesScope scope = SeriesScope.all;
    if (event != null && midSeries) {
      final bool changed =
          moved ||
          _repeatDirty ||
          title != event.title ||
          time != event.startsAt ||
          offsets != event.reminderOffsets ||
          _note.text.trim() != (event.note ?? '');
      if (!changed) {
        Navigator.of(context).pop();
        return;
      }
      final SeriesScope? picked = await showSeriesScopeDialog(
        context,
        title: AppTexts.seriesEditTitle,
        message: AppTexts.seriesEditBody,
        followingNote: AppTexts.seriesMessage(
          TaskLabels.formDate(_initialDate, now: ref.read(clockProvider)()),
        ),
        allowAll: !moved,
      );
      if (picked == null || !mounted) {
        return;
      }
      scope = picked;
    }
    final bool split = midSeries && scope == SeriesScope.following;
    // "Semua" tanpa memindah tanggal mempertahankan tanggal awal seri.
    final String startsOn = event != null && midSeries && !split && !moved
        ? event.startsOn
        : _date;
    final String? previous = event?.repeatRule;
    final String? repeatRule = split && previous != null
        ? EventSeries.following(
            rule: _repeat,
            previous: previous,
            startsOn: event!.startsOn,
            occurrence: _initialDate,
            newStart: _date,
          )
        : _repeatDirty
        ? _repeat?.encode()
        : previous;
    setState(() => _busy = true);
    try {
      final repository = ref.read(eventReminderRepositoryProvider);
      if (event != null && split) {
        await repository.splitSeries(
          event,
          _initialDate,
          title: title,
          startsOn: startsOn,
          startsAt: time,
          note: _note.text,
          reminderOffsets: offsets,
          repeatRule: repeatRule,
        );
      } else {
        await repository.save(
          id: event?.id,
          title: title,
          startsOn: startsOn,
          startsAt: time,
          note: _note.text,
          reminderOffsets: offsets,
          repeatRule: _repeatDirty
              ? Value<String?>(repeatRule)
              : const Value<String?>.absent(),
        );
      }
    } on Object {
      if (mounted) {
        setState(() => _busy = false);
        Snack.show(context, AppTexts.eventSaveFailed);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    // Semua waktu pengingat sudah lewat: beri tahu, acara tetap tersimpan.
    final bool silent = ReminderPlanner.build(
      tasks: const <ReminderTask>[],
      events: <ReminderEvent>[
        ReminderEvent(
          id: 'cek',
          title: title,
          startsOn: startsOn,
          startsAt: time,
          reminderOffsets: offsets,
          repeatRule: repeatRule,
        ),
      ],
      reminderOffsets: '',
      now: ref.read(clockProvider)(),
    ).isEmpty;
    if (silent) {
      Snack.show(context, AppTexts.eventReminderPassed);
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete(EventReminder event) async {
    final bool deleted = await confirmAndDeleteEvent(
      context,
      ref,
      event,
      occurrence: _initialDate,
    );
    if (deleted && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickRepeat() async {
    final RepeatChoice? choice = await showEventRepeatSheet(
      context,
      rule: _repeat,
      start: _date,
      now: ref.read(clockProvider)(),
    );
    // Aturan yang tidak berubah tidak menandai seri sebagai diubah.
    if (choice == null ||
        !mounted ||
        choice.rule?.encode() == _repeat?.encode()) {
      return;
    }
    setState(() {
      _repeat = choice.rule;
      _repeatDirty = true;
      _repeatError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final DateTime now = ref.watch(clockProvider)();
    final EventReminder? event = widget.event;
    final String? time = _time;
    final List<int> choices = <int>{
      ..._allDay ? _allDayChoices : _timedChoices,
      ..._offsets,
    }.toList()..sort();

    final RepeatRule? repeat = _repeat;

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(
        backgroundColor: colors.card,
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: AppTexts.close,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(RbIcons.close, color: colors.primary),
        ),
        titleSpacing: 0,
        centerTitle: false,
        title: Semantics(
          header: true,
          child: Text(
            event == null ? AppTexts.eventNew : AppTexts.eventEdit,
            style: text.h3,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ColoredBox(
                    color: colors.card,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        space.screenPadding,
                        0,
                        space.screenPadding,
                        space.sm,
                      ),
                      child: EventTitleField(
                        key: const Key('event_title'),
                        controller: _title,
                        errorText: _titleError,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(space.screenPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        EventFormCard(
                          child: Column(
                            children: <Widget>[
                              EventFormRow(
                                key: const Key('event_date'),
                                icon: RbIcons.calendar,
                                label: AppTexts.eventDateLabel,
                                value: TaskLabels.formDate(_date, now: now),
                                onTap: _pickDate,
                              ),
                              EventFormRow(
                                key: const Key('event_all_day'),
                                icon: RbIcons.periodNoon,
                                label: AppTexts.eventAllDay,
                                onTap: () => _setAllDay(!_allDay),
                                trailing: Switch(
                                  value: _allDay,
                                  onChanged: _setAllDay,
                                  activeTrackColor: colors.primary,
                                  activeThumbColor: colors.onPrimary,
                                  inactiveTrackColor: colors.hairline,
                                  inactiveThumbColor: colors.card,
                                  trackOutlineColor:
                                      const WidgetStatePropertyAll<Color>(
                                        Colors.transparent,
                                      ),
                                ),
                              ),
                              if (!_allDay)
                                EventFormRow(
                                  key: const Key('event_time'),
                                  icon: RbIcons.clock,
                                  label: AppTexts.eventTimeLabel,
                                  value: time == null
                                      ? AppTexts.eventPickTime
                                      : TaskLabels.time(time),
                                  onTap: _pickTime,
                                ),
                              EventFormRow(
                                key: const Key('event_repeat'),
                                icon: RbIcons.repeat,
                                label: AppTexts.repeatLabel,
                                value: repeat == null
                                    ? AppTexts.eventRepeatNone
                                    : RepeatField.freqLabel(repeat.freq),
                                onTap: _pickRepeat,
                                divider: false,
                              ),
                            ],
                          ),
                        ),
                        if (_repeatError case final String error)
                          Padding(
                            padding: EdgeInsets.only(top: space.xs),
                            child: Text(
                              error,
                              style: text.small.copyWith(color: colors.danger),
                            ),
                          ),
                        SizedBox(height: space.md),
                        EventFormCard(
                          child: Padding(
                            padding: EdgeInsets.all(space.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  AppTexts.eventRemindLabel,
                                  style: text.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: space.sm),
                                LayoutBuilder(
                                  builder: (_, BoxConstraints box) => Wrap(
                                    spacing: space.sm,
                                    runSpacing: space.sm,
                                    children: <Widget>[
                                      for (final int offset in choices)
                                        SizedBox(
                                          width: (box.maxWidth - space.sm) / 2,
                                          child: EventOffsetChip(
                                            key: Key('event_offset_$offset'),
                                            label: _allDay
                                                ? AppTexts.eventOffsetDay(
                                                    offset,
                                                  )
                                                : AppTexts.eventOffset(
                                                    offset,
                                                    allDay: false,
                                                  ),
                                            selected: _offsets.contains(offset),
                                            onTap: () => _toggle(offset),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: space.sm),
                                Text(
                                  _allDay
                                      ? AppTexts.eventRemindAllDayAt(
                                          TaskLabels.time(
                                            FloatingTime.formatTime(
                                              AppConstants.reminderDateOnlyHour,
                                              0,
                                            ),
                                          ),
                                        )
                                      : AppTexts.eventRemindMinimum,
                                  style: text.caption,
                                ),
                                if (_formError case final String error)
                                  Padding(
                                    padding: EdgeInsets.only(top: space.xs),
                                    child: Text(
                                      error,
                                      style: text.small.copyWith(
                                        color: colors.danger,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: space.md),
                        EventFormCard(
                          child: Padding(
                            padding: EdgeInsets.all(space.md),
                            child: EventNoteField(controller: _note),
                          ),
                        ),
                        if (event != null) ...<Widget>[
                          SizedBox(height: space.md),
                          TextButton(
                            key: const Key('event_delete'),
                            style: TextButton.styleFrom(
                              foregroundColor: colors.danger,
                            ),
                            onPressed: _busy ? null : () => _delete(event),
                            child: const Text(AppTexts.delete),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ColoredBox(
            color: colors.card,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: space.screenPadding,
                  vertical: space.sm,
                ),
                child: TapShrink(
                  child: FilledButton(
                    key: const Key('event_save'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(RbSize.touchTarget),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _busy ? null : _save,
                    child: const Text(AppTexts.settingsOffsetsSave),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
