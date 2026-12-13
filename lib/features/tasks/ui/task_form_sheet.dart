import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict.dart';
import 'package:relaxplan/features/sleep/state/sleep_providers.dart';
import 'package:relaxplan/features/sleep/ui/sleep_conflict_dialog.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_form_validation.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';

/// Hasil formulir tugas yang ditutup dengan sukses.
enum TaskFormOutcome { created, updated, deleted }

/// Membuka formulir tambah tugas (SCR-P10) atau ubah tugas bila [task]
/// diberikan. [prefill] mengisi formulir tambah (dari Bagi dengan AI atau
/// tanggal hari yang dibuka di Jadwal; bisa juga membawa blok waktu).
/// Mengembalikan null bila ditutup tanpa perubahan.
Future<TaskFormOutcome?> showTaskFormSheet(
  BuildContext context, {
  Task? task,
  TaskDraft? prefill,
}) {
  return AppBottomSheet.show<TaskFormOutcome>(
    context,
    title: task == null ? AppTexts.addTask : AppTexts.editTask,
    builder: (sheetContext) => TaskFormSheet(task: task, prefill: prefill),
  );
}

/// Isi formulir tugas: nama, deskripsi, kategori, prioritas, tenggat
/// (tanggal dan jam), blok waktu (jam mulai dan selesai, TASK-P072), estimasi, dan (saat ubah) status. Subtugas dikelola di
/// Detail tugas. Formulir tambah juga membuka "Bagi dengan AI".
class TaskFormSheet extends ConsumerStatefulWidget {
  const TaskFormSheet({super.key, this.task, this.prefill});

  final Task? task;

  /// Isian awal formulir tambah.
  final TaskDraft? prefill;

  @override
  ConsumerState<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends ConsumerState<TaskFormSheet> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _estimate;
  late String? _categoryId;
  late int _priority;
  late String? _dueDate;
  late String? _dueTime;
  late String? _startTime;
  late String? _endTime;
  late int _status;
  TaskFormErrors _errors = const TaskFormErrors();
  bool _saving = false;
  bool _failed = false;

  /// Dialog jam tidur sudah tampil pada formulir ini (sekali per tugas,
  /// FR-P026); dipakai juga untuk mengingatnya setelah tersimpan.
  bool _sleepAsked = false;

  @override
  void initState() {
    super.initState();
    final Task? task = widget.task;
    final TaskDraft? prefill = widget.prefill;
    _title = TextEditingController(text: task?.title ?? prefill?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _estimate = TextEditingController(
      text: task?.estimateMinutes?.toString() ?? '',
    );
    _categoryId = task?.categoryId ?? prefill?.categoryId;
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate ?? prefill?.dueDate;
    _dueTime = task?.dueTime;
    _startTime = task?.startTime ?? prefill?.startTime;
    _endTime = task?.endTime ?? prefill?.endTime;
    _status = task?.status ?? TaskStatus.todo;
    // Menjaga pengaturan tetap termuat untuk dialog jam tidur (FR-P026).
    ref.listenManual<AsyncValue<SettingsRow>>(
      settingsProvider,
      (previous, next) {},
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _estimate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DayClock clock = ref.read(dayClockProvider);
    final DateTime now = ref.read(clockProvider)();
    final DateTime initial =
        FloatingTime.parseDate(_dueDate) ??
        FloatingTime.parseDate(clock.displayDate(now)) ??
        now;
    final DateTime first = DateTime(AppConstants.datePickerFirstYear);
    final DateTime last = DateTime(AppConstants.datePickerLastYear, 12, 31);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _dueDate = FloatingTime.formatDate(picked));
  }

  Future<void> _pickTime() async {
    final ({int hour, int minute})? current = FloatingTime.parseTime(_dueTime);
    final TimeOfDay initial = current == null
        ? TimeOfDay.fromDateTime(ref.read(clockProvider)())
        : TimeOfDay(hour: current.hour, minute: current.minute);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _dueTime = FloatingTime.formatTime(picked.hour, picked.minute);
    });
  }

  /// Memilih jam mulai ([isStart]) atau jam selesai blok waktu (TASK-P072).
  /// Jam awal pemilih: nilai yang ada, lalu jam mulai, lalu jam sekarang.
  Future<void> _pickBlockTime({required bool isStart}) async {
    final ({int hour, int minute})? current = FloatingTime.parseTime(
      isStart ? _startTime : (_endTime ?? _startTime),
    );
    final TimeOfDay initial = current == null
        ? TimeOfDay.fromDateTime(ref.read(clockProvider)())
        : TimeOfDay(hour: current.hour, minute: current.minute);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) {
      return;
    }
    final String value = FloatingTime.formatTime(picked.hour, picked.minute);
    setState(() {
      if (isStart) {
        _startTime = value;
      } else {
        _endTime = value;
      }
      _errors = TaskFormErrors(
        title: _errors.title,
        description: _errors.description,
        estimate: _errors.estimate,
      );
    });
  }

  void _clearBlock() {
    setState(() {
      _startTime = null;
      _endTime = null;
      _errors = TaskFormErrors(
        title: _errors.title,
        description: _errors.description,
        estimate: _errors.estimate,
      );
    });
  }

  void _clearDue() {
    setState(() {
      _dueDate = null;
      _dueTime = null;
      // Blok waktu hanya berarti bila tanggal ada (Schema ENT-P03).
      _startTime = null;
      _endTime = null;
    });
  }

  /// Menanyakan dialog bentrok jam tidur bila perlu (SCR-P32, FR-P026).
  /// Mengembalikan false bila pengguna memilih tetap di formulir (pindah ke
  /// slot lain atau menutup dialog); true bila penyimpanan boleh lanjut,
  /// dengan jam blok sudah digeser bila pengguna memilih begitu.
  ///
  /// Dialog hanya muncul bila saklar "saran jam tidur" menyala, tugas
  /// belum selesai, jadwalnya baru atau berubah, melewati jendela tidur,
  /// dan tugasnya belum pernah ditanya.
  Future<bool> _resolveSleepConflict() async {
    final String? dueDate = _dueDate;
    final String? startTime = dueDate == null ? null : _startTime;
    final String? endTime = startTime == null ? null : _endTime;
    if (_sleepAsked || startTime == null || _status == TaskStatus.done) {
      return true;
    }
    // Dipantau sejak formulir dibuka (initState), jadi sudah termuat saat
    // Simpan; tidak ditunggu agar simpan tidak pernah tertahan.
    final SettingsRow? settings = ref.read(settingsProvider).value;
    if (settings == null || !settings.sleepConflictHintEnabled) {
      return true;
    }
    final SleepWindow? window = SleepWindow.from(
      bedtime: settings.bedtime,
      targetMinutes: settings.sleepTargetMinutes,
    );
    final Task? task = widget.task;
    if (window == null ||
        !SleepConflictCheck.blockChanged(
          saved: task == null
              ? null
              : (
                  dueDate: task.dueDate,
                  startTime: task.startTime,
                  endTime: task.endTime,
                ),
          dueDate: dueDate,
          startTime: startTime,
          endTime: endTime,
        )) {
      return true;
    }
    final SleepConflict? conflict = SleepConflictCheck.find(
      window: window,
      startTime: startTime,
      endTime: endTime,
    );
    if (conflict == null) {
      return true;
    }
    if (task != null &&
        ref.read(sleepPromptStoreProvider).wasPrompted(task.id)) {
      return true;
    }
    final String? shiftedStart = conflict.shiftedStart;
    // Ditandai sebelum dialog tampil: ketukan ganda pada "Simpan" tidak
    // boleh membuka dialog dua kali.
    _sleepAsked = true;
    final SleepChoice? choice = await showSleepConflictDialog(
      context,
      shiftedStart: shiftedStart,
      shiftedIsMorning:
          shiftedStart == null || window.wakeMinutes < AppConstants.noonMinutes,
    );
    if (!mounted) {
      return false;
    }
    switch (choice) {
      case SleepChoice.keep:
        return true;
      case SleepChoice.shift:
        setState(() {
          _startTime = conflict.shiftedStart;
          _endTime = conflict.shiftedEnd;
        });
        return true;
      case SleepChoice.pickAnother:
      case null:
        return false;
    }
  }

  /// Mengingat bahwa dialog jam tidur sudah ditanyakan untuk [taskId], agar
  /// tidak muncul lagi (FR-P026). Gagal menyimpan penanda tidak boleh
  /// menggagalkan penyimpanan tugas.
  Future<void> _rememberSleepPrompt(String? taskId) async {
    if (!_sleepAsked || taskId == null) {
      return;
    }
    try {
      await ref.read(sleepPromptStoreProvider).markPrompted(taskId);
    } on Object {
      // Paling buruk dialog tampil sekali lagi; bukan galat bagi pengguna.
    }
  }

  Future<void> _save() async {
    final TaskFormErrors errors = TaskFormValidator.validate(
      title: _title.text,
      description: _description.text,
      estimateText: _estimate.text,
      startTime: _dueDate == null ? null : _startTime,
      endTime: _dueDate == null ? null : _endTime,
    );
    if (errors.hasAny) {
      setState(() {
        _errors = errors;
        _failed = false;
      });
      return;
    }
    if (!await _resolveSleepConflict()) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _errors = const TaskFormErrors();
      _saving = true;
      _failed = false;
    });

    final TaskDraft draft = TaskDraft(
      title: _title.text,
      description: _description.text,
      categoryId: _categoryId,
      priority: _priority,
      dueDate: _dueDate,
      dueTime: _dueTime,
      startTime: _dueDate == null ? null : _startTime,
      endTime: _dueDate == null || _startTime == null ? null : _endTime,
      estimateMinutes: TaskFormValidator.parseEstimate(_estimate.text),
    );
    final Task? task = widget.task;
    final TaskActions actions = ref.read(taskActionsProvider);
    String? savedId = task?.id;
    final bool ok;
    if (task != null) {
      ok = await actions.update(
        task.id,
        draft,
        status: _status == task.status ? null : _status,
      );
    } else if (_sleepAsked) {
      // ID dibutuhkan untuk mengingat bahwa dialog jam tidur sudah ditanya.
      savedId = await actions.createReturningId(draft);
      ok = savedId != null;
    } else {
      ok = await actions.create(draft);
    }
    if (ok) {
      await _rememberSleepPrompt(savedId);
    }
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(
        context,
      ).pop(task == null ? TaskFormOutcome.created : TaskFormOutcome.updated);
      return;
    }
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  /// Menutup sheet lalu membuka Bagi dengan AI dengan nama, kategori, dan
  /// tenggat yang sudah diisi.
  void _openSplit() {
    final GoRouter router = GoRouter.of(context);
    final SplitPrefill prefill = SplitPrefill(
      title: _title.text.trim(),
      categoryId: _categoryId,
      deadline: _dueDate,
    );
    Navigator.of(context).pop();
    unawaited(router.push(AppRoutes.split, extra: prefill));
  }

  Future<void> _delete() async {
    final Task? task = widget.task;
    if (task == null) {
      return;
    }
    final bool confirmed = await AppConfirmDialog.show(
      context,
      title: AppTexts.deleteTaskTitle,
      message: AppTexts.deleteTaskBody,
      confirmLabel: AppTexts.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final bool ok = await ref.read(taskActionsProvider).delete(task.id);
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pop(TaskFormOutcome.deleted);
      return;
    }
    setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final bool isEdit = widget.task != null;
    final List<Category> categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final String? dueDate = _dueDate;
    final String? dueTime = _dueTime;
    final String? startTime = _startTime;
    final String? endTime = _endTime;
    final String? blockError = _errors.timeBlock;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_failed) ...<Widget>[
            ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.errorGeneric,
              onRetry: isEdit ? null : _save,
            ),
            SizedBox(height: space.lg),
          ],
          InputField(
            key: const Key('task_title_field'),
            label: AppTexts.taskNameLabel,
            hint: AppTexts.taskNameHint,
            controller: _title,
            errorText: _errors.title,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: space.lg),
          const _FieldLabel(AppTexts.categoryLabel),
          Wrap(
            spacing: space.sm,
            runSpacing: space.xs,
            children: <Widget>[
              AppChip(
                label: AppTexts.noCategory,
                icon: RbIcons.uncategorized,
                selected: _categoryId == null,
                onTap: () => setState(() => _categoryId = null),
              ),
              for (final Category c in categories)
                AppChip(
                  label: c.name,
                  icon: RbIcons.category(c.iconKey),
                  background: colors.categoryBackground(c.colorKey),
                  selected: _categoryId == c.id,
                  onTap: () => setState(() => _categoryId = c.id),
                ),
            ],
          ),
          SizedBox(height: space.lg),
          const _FieldLabel(AppTexts.priorityLabel),
          Wrap(
            spacing: space.sm,
            runSpacing: space.xs,
            children: <Widget>[
              for (final int p in const <int>[
                TaskPriority.high,
                TaskPriority.medium,
                TaskPriority.low,
              ])
                AppChip(
                  label: TaskLabels.priority(p),
                  icon: RbIcons.flag,
                  selected: _priority == p,
                  onTap: () => setState(() => _priority = p),
                ),
            ],
          ),
          SizedBox(height: space.lg),
          const _FieldLabel(AppTexts.dueLabel),
          Wrap(
            spacing: space.sm,
            runSpacing: space.sm,
            children: <Widget>[
              DateTimePill(
                key: const Key('task_due_date_pill'),
                icon: RbIcons.calendar,
                hint: AppTexts.pickDate,
                semanticsLabel: AppTexts.pickDate,
                value: dueDate == null ? null : TaskLabels.fullDate(dueDate),
                onTap: _pickDate,
              ),
              DateTimePill(
                key: const Key('task_due_time_pill'),
                icon: RbIcons.clock,
                hint: AppTexts.pickTime,
                semanticsLabel: AppTexts.pickTime,
                value: dueTime == null ? null : TaskLabels.time(dueTime),
                // Jam hanya berarti bila tanggal ada (Schema ENT-P03).
                onTap: dueDate == null ? null : _pickTime,
              ),
            ],
          ),
          if (dueDate != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: _clearDue,
                child: const Text(AppTexts.clearDue),
              ),
            ),
          if (dueDate != null) ...<Widget>[
            SizedBox(height: space.lg),
            const _FieldLabel(AppTexts.timeBlockLabel),
            Text(AppTexts.timeBlockHint, style: context.rbText.small),
            SizedBox(height: space.sm),
            Wrap(
              spacing: space.sm,
              runSpacing: space.sm,
              children: <Widget>[
                DateTimePill(
                  key: const Key('task_start_time_pill'),
                  icon: RbIcons.clock,
                  hint: AppTexts.pickStartTime,
                  semanticsLabel: AppTexts.startTimeSemantics,
                  value: startTime == null ? null : TaskLabels.time(startTime),
                  onTap: () => _pickBlockTime(isStart: true),
                ),
                DateTimePill(
                  key: const Key('task_end_time_pill'),
                  icon: RbIcons.clock,
                  hint: AppTexts.pickEndTime,
                  semanticsLabel: AppTexts.endTimeSemantics,
                  value: endTime == null ? null : TaskLabels.time(endTime),
                  onTap: () => _pickBlockTime(isStart: false),
                ),
              ],
            ),
            if (blockError != null)
              Semantics(
                liveRegion: true,
                container: true,
                child: Padding(
                  key: const Key('task_time_block_error'),
                  padding: EdgeInsets.only(top: space.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        RbIcons.errorField,
                        size: RbSize.iconSmall,
                        color: colors.danger,
                      ),
                      SizedBox(width: space.xs),
                      Expanded(
                        child: Text(
                          blockError,
                          style: context.rbText.small.copyWith(
                            color: colors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (startTime != null || endTime != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('task_clear_block_button'),
                  onPressed: _clearBlock,
                  child: const Text(AppTexts.clearTimeBlock),
                ),
              ),
          ],
          SizedBox(height: space.lg),
          InputField(
            key: const Key('task_estimate_field'),
            label: AppTexts.estimateLabel,
            hint: AppTexts.estimateHint,
            controller: _estimate,
            errorText: _errors.estimate,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
          SizedBox(height: space.lg),
          InputField(
            key: const Key('task_description_field'),
            label: AppTexts.descriptionLabel,
            controller: _description,
            errorText: _errors.description,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
          ),
          if (isEdit) ...<Widget>[
            SizedBox(height: space.lg),
            const _FieldLabel(AppTexts.statusLabel),
            AppSegmentedControl<int>(
              segments: const <AppSegment<int>>[
                AppSegment<int>(
                  value: TaskStatus.todo,
                  label: AppTexts.statusTodo,
                ),
                AppSegment<int>(
                  value: TaskStatus.doing,
                  label: AppTexts.statusDoing,
                ),
                AppSegment<int>(
                  value: TaskStatus.done,
                  label: AppTexts.statusDone,
                ),
              ],
              selected: _status,
              onChanged: (int value) => setState(() => _status = value),
            ),
          ],
          SizedBox(height: space.xl),
          FilledButton(
            key: const Key('task_save_button'),
            onPressed: _saving ? null : _save,
            child: Text(_saving ? AppTexts.processing : AppTexts.saveTask),
          ),
          // Tidak ditawarkan bila formulir ini dibuka dari Bagi dengan AI.
          if (!isEdit && widget.prefill == null) ...<Widget>[
            SizedBox(height: space.sm),
            OutlinedButton.icon(
              key: const Key('task_split_button'),
              onPressed: _saving ? null : _openSplit,
              icon: const Icon(RbIcons.ai),
              label: const Text(AppTexts.splitTitle),
            ),
          ],
          if (isEdit) ...<Widget>[
            SizedBox(height: space.sm),
            TextButton(
              key: const Key('task_delete_button'),
              style: TextButton.styleFrom(foregroundColor: colors.danger),
              onPressed: _saving ? null : _delete,
              child: const Text(AppTexts.deleteTask),
            ),
          ],
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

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
