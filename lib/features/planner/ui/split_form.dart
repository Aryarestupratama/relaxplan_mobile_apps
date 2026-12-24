import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_minutes_suggestion.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';
import 'package:relaxplan/features/planner/ui/split_advanced_section.dart';
import 'package:relaxplan/features/planner/ui/split_category_chip.dart';
import 'package:relaxplan/features/planner/ui/split_estimate_field.dart';
import 'package:relaxplan/features/planner/ui/split_estimate_hint.dart';
import 'package:relaxplan/features/planner/ui/split_minutes_stepper.dart';
import 'package:relaxplan/features/planner/ui/split_options.dart';
import 'package:relaxplan/features/planner/ui/split_weekday_row.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_estimate_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';

/// Formulir Bagi dengan AI (SCR-P13, FR-P012). Hanya isian di sini yang
/// dikirim (FR-P018). Urutan: nama, kategori, dua tanggal sebaris, estimasi,
/// stepper waktu per hari, lingkaran hari, lalu "Opsi lanjutan" (jam belajar,
/// pengingat, catatan). Tombol "Buat pembagian" menempel di bawah layar.
class SplitForm extends ConsumerStatefulWidget {
  const SplitForm({required this.prefill, super.key});

  final SplitPrefill prefill;

  @override
  ConsumerState<SplitForm> createState() => _SplitFormState();
}

class _SplitFormState extends ConsumerState<SplitForm> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  bool _advanced = false;

  /// "Waktu per hari": sasaran gulir dan fokus dari "Tambah waktu".
  final GlobalKey _minutesKey = GlobalKey();
  final FocusNode _minutesFocus = FocusNode(debugLabel: 'split_minutes');
  bool _minutesFocused = false;

  @override
  void initState() {
    super.initState();
    final SplitDraft draft = ref
        .read(splitControllerProvider(widget.prefill))
        .draft;
    _title = TextEditingController(text: draft.title);
    _note = TextEditingController(text: draft.note);
    if (ref.read(splitControllerProvider(widget.prefill)).focusMinutes) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showMinutes());
    }
  }

  void _showMinutes() {
    final BuildContext? target = _minutesKey.currentContext;
    if (!mounted || target == null) {
      return;
    }
    _minutesFocus.requestFocus();
    unawaited(Scrollable.ensureVisible(target, alignment: 0.3));
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _minutesFocus.dispose();
    super.dispose();
  }

  SplitController get _controller =>
      ref.read(splitControllerProvider(widget.prefill).notifier);

  SplitDraft get _draft =>
      ref.read(splitControllerProvider(widget.prefill)).draft;

  /// Pemilih tanggal dari "hari" ini sampai setahun ke depan.
  Future<String?> _pickDate(String? current) async {
    final DateTime now = ref.read(clockProvider)();
    final DateTime first =
        FloatingTime.parseDate(ref.read(dayClockProvider).displayDate(now)) ??
        now;
    final DateTime last = DateTime(first.year + 1, first.month, first.day);
    DateTime initial = FloatingTime.parseDate(current) ?? first;
    if (initial.isBefore(first) || initial.isAfter(last)) {
      initial = first;
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null || !mounted) {
      return null;
    }
    return FloatingTime.formatDate(picked);
  }

  Future<void> _pickStart() async {
    final String? picked = await _pickDate(_draft.startDate);
    if (picked != null) {
      _controller.edit(_draft.copyWith(startDate: picked));
    }
  }

  Future<void> _pickDeadline() async {
    final String? picked = await _pickDate(_draft.deadline ?? _draft.startDate);
    if (picked != null) {
      _controller.edit(_draft.copyWith(deadline: picked));
    }
  }

  Future<void> _pickEstimate() async {
    final TaskEstimateResult? picked = await showTaskEstimateSheet(
      context,
      initialMinutes: _draft.estimateMinutes,
      focusMinutes: ref.read(focusMinutesProvider)(FocusKind.focus),
    );
    if (picked != null && mounted) {
      _controller.edit(_draft.withEstimate(picked.minutes));
    }
  }

  void _toggleDay(int weekday) {
    final Set<int> days = <int>{..._draft.skipWeekdays};
    if (!days.remove(weekday)) {
      days.add(weekday);
    }
    _controller.edit(_draft.copyWith(skipWeekdays: days));
  }

  @override
  Widget build(BuildContext context) {
    final SplitState state = ref.watch(splitControllerProvider(widget.prefill));
    final SplitDraft draft = state.draft;
    final List<Category> categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.read(clockProvider)();
    final String? deadline = draft.deadline;
    final String? notice = state.notice;
    final SplitEstimateStatus? estimate = _controller.estimateStatus();
    final EdgeInsets inset = EdgeInsets.symmetric(
      horizontal: space.screenPadding,
    );

    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: space.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: inset,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (notice != null) ...<Widget>[
                        ErrorAlert(icon: RbIcons.errorField, message: notice),
                        SizedBox(height: space.lg),
                      ],
                      InputField(
                        key: const Key('split_title_field'),
                        label: AppTexts.taskNameLabel,
                        hint: AppTexts.taskNameHint,
                        controller: _title,
                        errorText: state.errors.title,
                        textInputAction: TextInputAction.next,
                        onChanged: (String v) =>
                            _controller.edit(_draft.copyWith(title: v)),
                      ),
                      SizedBox(height: space.lg),
                      const _Label(AppTexts.categoryLabel),
                      Wrap(
                        spacing: space.sm,
                        runSpacing: space.xs,
                        children: <Widget>[
                          for (final Category c in categories)
                            SplitCategoryChip(
                              label: c.name,
                              dotColor: colors.categoryDot(c.colorKey),
                              selected: draft.categoryId == c.id,
                              onTap: () =>
                                  _controller.edit(_draft.withCategory(c.id)),
                            ),
                          SplitCategoryChip(
                            label: AppTexts.noCategory,
                            dotColor: colors.textMuted,
                            selected: draft.categoryId == null,
                            onTap: () =>
                                _controller.edit(_draft.withCategory(null)),
                          ),
                        ],
                      ),
                      _FieldError(state.errors.category),
                      SizedBox(height: space.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: _DateField(
                              label: AppTexts.splitStartLabel,
                              pillKey: const Key('split_start_pill'),
                              value: TaskLabels.shortFormDate(
                                draft.startDate,
                                now: now,
                              ),
                              error: state.errors.startDate,
                              onTap: () => unawaited(_pickStart()),
                            ),
                          ),
                          SizedBox(width: space.md),
                          Expanded(
                            child: _DateField(
                              label: AppTexts.splitDeadlineLabel,
                              pillKey: const Key('split_deadline_pill'),
                              value: deadline == null
                                  ? null
                                  : TaskLabels.shortFormDate(
                                      deadline,
                                      now: now,
                                    ),
                              error: state.errors.deadline,
                              onTap: () => unawaited(_pickDeadline()),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: space.lg),
                      const _Label(AppTexts.splitEstimateFieldLabel),
                      SplitEstimateField(
                        key: const Key('split_estimate_field'),
                        minutes: draft.estimateMinutes,
                        onTap: () => unawaited(_pickEstimate()),
                      ),
                      _FieldError(state.errors.estimate),
                      SizedBox(height: space.lg),
                      Focus(
                        key: _minutesKey,
                        focusNode: _minutesFocus,
                        onFocusChange: (bool focused) =>
                            setState(() => _minutesFocused = focused),
                        child: DecoratedBox(
                          key: const Key('split_minutes_area'),
                          decoration: BoxDecoration(
                            color: _minutesFocused ? colors.tint : null,
                            borderRadius: RbRadius.input,
                          ),
                          child: SplitMinutesStepper(
                            minutes: draft.minutes,
                            onChanged: (int v) =>
                                _controller.edit(_draft.copyWith(minutes: v)),
                          ),
                        ),
                      ),
                      _FieldError(state.errors.minutes),
                      if (estimate != null)
                        SplitEstimateHint(
                          status: estimate,
                          minutes: draft.minutes,
                          onUseSuggested: _controller.useSuggestedMinutes,
                        ),
                      SizedBox(height: space.lg),
                      const _Label(AppTexts.splitSkipLabel),
                    ],
                  ),
                ),
                // Hampir selebar layar: tujuh sel perlu >= 48dp (RULE-P055).
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: space.sm),
                  child: SplitWeekdayRow(
                    skipped: draft.skipWeekdays,
                    onToggle: _toggleDay,
                  ),
                ),
                Padding(
                  padding: inset,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _FieldError(state.errors.skipWeekdays),
                      SizedBox(height: space.lg),
                      SplitAdvancedSection(
                        // Galat catatan tidak boleh tersembunyi.
                        expanded: _advanced || state.errors.note != null,
                        onToggle: () => setState(() => _advanced = !_advanced),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const _Label(AppTexts.splitPeriodLabel),
                            SplitPeriodGrid(
                              selected: draft.preferredPeriod,
                              onChanged: (StudyPeriod? period) =>
                                  _controller.edit(_draft.withPeriod(period)),
                            ),
                            SizedBox(height: space.lg),
                            const _Label(AppTexts.splitRemindLabel),
                            SplitReminderList(
                              selected: draft.reminderOffsets,
                              onChanged: (Set<int> offsets) => _controller.edit(
                                _draft.copyWith(reminderOffsets: offsets),
                              ),
                            ),
                            SizedBox(height: space.lg),
                            InputField(
                              key: const Key('split_note_field'),
                              label: AppTexts.splitNoteLabel,
                              hint: AppTexts.splitNoteHint,
                              controller: _note,
                              errorText: state.errors.note,
                              maxLines: 4,
                              keyboardType: TextInputType.multiline,
                              onChanged: (String v) =>
                                  _controller.edit(_draft.copyWith(note: v)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: space.lg),
                      Text(AppTexts.splitPrivacyNote, style: text.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.sm,
            space.screenPadding,
            space.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (state.errors.hasAny) ...<Widget>[
                const ErrorAlert(
                  icon: RbIcons.errorField,
                  message: AppTexts.splitCheckFields,
                ),
                SizedBox(height: space.md),
              ],
              FilledButton.icon(
                key: const Key('split_submit'),
                onPressed: () => unawaited(_controller.submit()),
                icon: const Icon(RbIcons.ai),
                label: const Text(AppTexts.splitSubmit),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Label di atas pil tanggal, pil selebar kolom (mockup 9), dan galat di
/// bawahnya.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.pillKey,
    required this.value,
    required this.error,
    required this.onTap,
  });

  final String label;
  final Key pillKey;
  final String? value;
  final String? error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Label(label),
        DateTimePill(
          key: pillKey,
          icon: RbIcons.calendar,
          hint: AppTexts.pickDate,
          semanticsLabel: label,
          value: value,
          stretch: true,
          showChevron: false,
          fieldStyle: true,
          onTap: onTap,
        ),
        _FieldError(error),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.rbSpace.xs),
      child: Text(
        text,
        style: context.rbText.small.copyWith(color: context.rbColors.primary),
      ),
    );
  }
}

/// Galat di bawah kontrol yang bukan [InputField]; diumumkan ke pembaca
/// layar.
class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String? message;

  @override
  Widget build(BuildContext context) {
    final String? error = message;
    if (error == null) {
      return const SizedBox.shrink();
    }
    final colors = context.rbColors;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: EdgeInsets.only(top: context.rbSpace.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              RbIcons.errorField,
              size: RbSize.iconSmall,
              color: colors.danger,
            ),
            SizedBox(width: context.rbSpace.xs),
            Expanded(
              child: Text(
                error,
                style: context.rbText.small.copyWith(color: colors.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
