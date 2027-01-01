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
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Formulir Bagi dengan AI (SCR-P13, FR-P012). Hanya isian di sini yang
/// dikirim (FR-P018). Urutan: nama, kategori, dua baris tanggal, estimasi,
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
    final EdgeInsets inset = EdgeInsets.symmetric(horizontal: space.lg);

    return Column(
      children: <Widget>[
        Expanded(
          child: ColoredBox(
            color: colors.surfaceAlt,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (notice != null) ...<Widget>[
                    ErrorAlert(icon: RbIcons.errorField, message: notice),
                    SizedBox(height: space.md),
                  ],
                  _Card(
                    padding: EdgeInsets.all(space.lg),
                    children: <Widget>[
                      InputField(
                        key: const Key('split_title_field'),
                        label: AppTexts.taskNameLabel,
                        hint: AppTexts.taskNameHint,
                        controller: _title,
                        errorText: state.errors.title,
                        textInputAction: TextInputAction.next,
                        filled: true,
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
                    ],
                  ),
                  _Card(
                    padding: EdgeInsets.symmetric(vertical: space.xs),
                    children: <Widget>[
                      _DateRow(
                        rowKey: const Key('split_start_pill'),
                        icon: RbIcons.calendar,
                        label: AppTexts.splitStartLabel,
                        value: TaskLabels.shortFormDate(
                          draft.startDate,
                          now: now,
                        ),
                        onTap: () => unawaited(_pickStart()),
                      ),
                      Padding(
                        padding: inset,
                        child: _FieldError(state.errors.startDate),
                      ),
                      Divider(height: 1, color: colors.hairline),
                      _DateRow(
                        rowKey: const Key('split_deadline_pill'),
                        icon: RbIcons.calendar,
                        label: AppTexts.splitDeadlineLabel,
                        value: deadline == null
                            ? null
                            : TaskLabels.shortFormDate(deadline, now: now),
                        onTap: () => unawaited(_pickDeadline()),
                      ),
                      Padding(
                        padding: inset,
                        child: _FieldError(state.errors.deadline),
                      ),
                      Divider(height: 1, color: colors.hairline),
                      SplitEstimateField(
                        key: const Key('split_estimate_field'),
                        minutes: draft.estimateMinutes,
                        onTap: () => unawaited(_pickEstimate()),
                      ),
                      Padding(
                        padding: inset,
                        child: _FieldError(state.errors.estimate),
                      ),
                      Divider(height: 1, color: colors.hairline),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: space.lg,
                          vertical: space.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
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
                                  onChanged: (int v) => _controller.edit(
                                    _draft.copyWith(minutes: v),
                                  ),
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
                          ],
                        ),
                      ),
                      Divider(height: 1, color: colors.hairline),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          space.lg,
                          space.md,
                          space.lg,
                          space.xs,
                        ),
                        child: const _Label(AppTexts.splitSkipLabel),
                      ),
                      // Selebar kartu: tujuh sel perlu >= 48dp (RULE-P055).
                      SplitWeekdayRow(
                        skipped: draft.skipWeekdays,
                        onToggle: _toggleDay,
                      ),
                      Padding(
                        padding: inset,
                        child: _FieldError(state.errors.skipWeekdays),
                      ),
                    ],
                  ),
                  _Card(
                    padding: inset,
                    children: <Widget>[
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
                              filled: true,
                              keyboardType: TextInputType.multiline,
                              onChanged: (String v) =>
                                  _controller.edit(_draft.copyWith(note: v)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: space.xs),
                    child: Text(AppTexts.splitPrivacyNote, style: text.small),
                  ),
                ],
              ),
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
              TapShrink(
                child: FilledButton.icon(
                  key: const Key('split_submit'),
                  onPressed: () => unawaited(_controller.submit()),
                  icon: const Icon(RbIcons.ai),
                  label: const Text(AppTexts.splitSubmit),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kartu putih berisi satu kelompok isian.
class _Card extends StatelessWidget {
  const _Card({required this.padding, required this.children});

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.rbSpace.md),
      child: Material(
        color: context.rbColors.card,
        borderRadius: RbRadius.group,
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Baris tanggal: ikon, nama, nilai, dan panah.
class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.rowKey,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final Key rowKey;
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final TextStyle style = context.rbText.small.copyWith(color: colors.text);
    final String shown = value ?? AppTexts.pickDate;

    return Semantics(
      key: rowKey,
      button: true,
      label: '$label, $shown',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.lg,
              vertical: space.xs,
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: RbSize.iconSmall, color: colors.primary),
                SizedBox(width: space.md),
                Expanded(child: Text(label, style: style)),
                SizedBox(width: space.sm),
                Flexible(
                  child: Text(shown, textAlign: TextAlign.end, style: style),
                ),
                SizedBox(width: space.xs),
                Icon(
                  RbIcons.chevronRight,
                  size: RbSize.iconStatus,
                  color: colors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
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
