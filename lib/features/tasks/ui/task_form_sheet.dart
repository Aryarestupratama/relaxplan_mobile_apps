import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_form_actions.dart';
import 'package:relaxplan/features/attachments/state/attachment_providers.dart';
import 'package:relaxplan/features/attachments/ui/task_attachments_sheet.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/eisenhower/state/assessment_actions.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/eisenhower/ui/importance_sheet.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_conflict_repository.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_providers.dart';
import 'package:relaxplan/features/sleep/ui/sleep_conflict_dialog.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_form_validation.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/repeat_field.dart';
import 'package:relaxplan/features/tasks/ui/task_choice_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_due_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_estimate_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_form_chip.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_note_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';
import 'package:relaxplan/features/tasks/ui/task_subtasks_sheet.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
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

/// Isi formulir tugas (mockup 10): nama, chip Tanggal, Jam, Prioritas,
/// Kategori, dan Ingatkan (tanggal, jam, dan pengingat diatur di sheet
/// Tenggat dan pengingat, mockup 11), bagian "Detail tambahan" berisi chip
/// Subtugas (hanya tambah), Estimasi, Catatan (masing-masing sub-sheet,
/// TASK-P103), dan Blok waktu (TASK-P072),
/// lalu "Bagi dengan AI" dan "Simpan tugas". Saat ubah ada juga status.
/// Subtugas tugas yang ada dikelola di Detail tugas.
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

  /// Penilaian Penting dan Mendesak (FR-P040a); kosong = belum dinilai.
  /// [_assessmentDirty] hanya benar bila pengguna mengubahnya di formulir ini.
  late bool? _important;
  late bool? _urgent;
  bool _assessmentDirty = false;
  late String? _dueDate;
  late String? _dueTime;
  late String? _startTime;
  late String? _endTime;
  late String? _reminderOffsets;
  late int _status;
  late bool _moreOpen;
  late bool _showBlock;
  late RepeatRule? _repeat;
  late bool _showRepeat;
  bool _repeatDirty = false;
  String? _repeatError;
  final List<String> _subtasks = <String>[];
  TaskFormErrors _errors = const TaskFormErrors();
  bool _saving = false;
  bool _failed = false;

  /// Dialog jam tidur sudah tampil pada formulir ini (sekali per tugas,
  /// FR-P026); dipakai juga untuk mengingatnya setelah tersimpan.
  bool _sleepAsked = false;

  /// Lampiran yang tersimpan (hanya saat ubah tugas; dimuat saat sheet
  /// Lampiran dibuka) dan perubahan yang menunggu tombol simpan.
  List<Attachment> _savedAttachments = const <Attachment>[];
  AttachmentSelection _attachments = const AttachmentSelection();

  /// Tautan catatan belajar yang diubah; diterapkan saat tugas disimpan.
  Map<String, bool> _noteLinks = const <String, bool>{};

  int get _attachmentCount =>
      _savedAttachments
          .where((Attachment a) => !_attachments.removedIds.contains(a.id))
          .length +
      _attachments.staged.length;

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
    _important = task?.isImportant;
    _urgent = task?.isUrgent;
    _dueDate = task?.dueDate ?? prefill?.dueDate;
    _dueTime = task?.dueTime;
    _startTime = task?.startTime ?? prefill?.startTime;
    _endTime = task?.endTime ?? prefill?.endTime;
    _reminderOffsets = task?.reminderOffsets;
    _status = task?.status ?? TaskStatus.todo;
    // Detail tambahan terbuka seperti mockup 10; isian yang sudah ada (mis.
    // saat ubah tugas) langsung tampil.
    _moreOpen = true;
    _showBlock = _startTime != null || _endTime != null;
    _repeat = RepeatRule.parse(task?.repeatRule);
    _showRepeat = _repeat != null;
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

  /// Membuka sheet Tenggat dan pengingat (mockup 11) dan menerapkan hasilnya.
  Future<void> _openDueSheet() async {
    final TaskDueResult? result = await showTaskDueSheet(
      context,
      date: _dueDate,
      time: _dueTime,
      offsets: _reminderOffsets,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _dueDate = result.date;
      _dueTime = result.time;
      _reminderOffsets = result.offsets;
      if (result.date == null) {
        // Blok waktu hanya berarti bila tanggal ada (Schema ENT-P03).
        _startTime = null;
        _endTime = null;
        _showBlock = false;
        _repeat = null;
        _showRepeat = false;
        _repeatDirty = false;
        _repeatError = null;
      }
    });
  }

  /// Membuka sheet Lampiran. Berkas baru hanya ditampung; diantre setelah
  /// tugas tersimpan (tugas baru belum ada di basis data).
  Future<void> _openAttachments() async {
    final Task? task = widget.task;
    if (task != null) {
      try {
        _savedAttachments = await ref
            .read(attachmentRepositoryProvider)
            .watchForOwner(AttachmentOwner.task, task.id)
            .first;
      } on Object {
        _savedAttachments = const <Attachment>[];
      }
    }
    if (!mounted) {
      return;
    }
    final AttachmentSelection? result = await showTaskAttachmentsSheet(
      context,
      existing: _savedAttachments,
      selection: _attachments,
      ownerType: AttachmentOwner.task,
      ownerId: widget.task?.id,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() => _attachments = result);
  }

  /// Menerapkan perubahan lampiran pada tugas yang sudah tersimpan. Mengembalikan
  /// false bila ada yang gagal; tugasnya tetap tersimpan.
  Future<bool> _applyAttachments(String taskId) {
    return AttachmentFormActions.apply(
      ref,
      ownerType: AttachmentOwner.task,
      ownerId: taskId,
      selection: _attachments,
    );
  }

  /// Cara menilai prioritas (Pengaturan): `matrix` membuka sheet penilaian,
  /// selain itu pilihan level (FR-P040a).
  Future<void> _pickPriority() async {
    final String? method = ref.read(settingsProvider).value?.priorityMethod;
    if (method != SettingsChoices.priorityMatrix) {
      await _pickLevel();
      return;
    }
    final ImportanceChoice? result = await showImportanceSheet(
      context,
      initialImportant: _important,
      initialUrgent: _urgent,
    );
    if (result == null || !mounted) {
      return;
    }
    if (result.useLevels) {
      // Memilih level untuk tugas ini saja: penilaian awal tugas dipertahankan
      // dan perubahan penilaian di formulir ini dibuang.
      final Task? task = widget.task;
      final int before = _priority;
      await _pickLevel();
      if (mounted && _priority != before) {
        setState(() {
          _important = task?.isImportant;
          _urgent = task?.isUrgent;
          _assessmentDirty = false;
        });
      }
      return;
    }
    final bool important = result.important ?? true;
    final bool urgent = result.urgent ?? true;
    setState(() {
      _important = important;
      _urgent = urgent;
      _assessmentDirty = true;
      _priority = priorityFromQuadrant(
        quadrantFrom(important: important, urgent: urgent),
      );
    });
  }

  Future<void> _pickLevel() async {
    final TaskChoice<int>? choice = await showTaskChoiceSheet<int>(
      context,
      title: AppTexts.pickPriorityTitle,
      selected: _priority,
      choices: <TaskChoice<int>>[
        for (final int p in const <int>[
          TaskPriority.high,
          TaskPriority.medium,
          TaskPriority.low,
        ])
          TaskChoice<int>(
            key: Key('task_priority_option_$p'),
            value: p,
            label: TaskLabels.priority(p),
            icon: RbIcons.flag,
            iconColor: _priorityColor(p),
          ),
      ],
    );
    if (choice == null || !mounted) {
      return;
    }
    setState(() => _priority = choice.value);
  }

  Future<void> _pickCategory(List<Category> categories) async {
    final TaskChoice<String?>? choice = await showTaskChoiceSheet<String?>(
      context,
      title: AppTexts.pickCategoryTitle,
      selected: _categoryId,
      choices: <TaskChoice<String?>>[
        for (final Category c in categories)
          TaskChoice<String?>(
            value: c.id,
            label: c.name,
            icon: RbIcons.category(c.iconKey),
          ),
        // Kategori opsional (OQ-P49); berada setelah kategori.
        const TaskChoice<String?>(
          value: null,
          label: AppTexts.noCategory,
          icon: RbIcons.uncategorized,
        ),
      ],
    );
    if (choice == null || !mounted) {
      return;
    }
    setState(() => _categoryId = choice.value);
  }

  Color _priorityColor(int priority) {
    final colors = context.rbColors;
    return switch (priority) {
      TaskPriority.high => colors.priorityHigh,
      TaskPriority.medium => colors.priorityMedium,
      _ => colors.primary,
    };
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

  Future<void> _openSubtasks() async {
    final List<String>? result = await showTaskSubtasksSheet(
      context,
      initial: _subtasks,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _subtasks
        ..clear()
        ..addAll(result);
    });
  }

  Future<void> _openEstimate() async {
    final TaskEstimateResult? result = await showTaskEstimateSheet(
      context,
      initialMinutes: TaskFormValidator.parseEstimate(_estimate.text),
      focusMinutes: ref.read(focusMinutesProvider)(FocusKind.focus),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _estimate.text = result.minutes?.toString() ?? '';
    });
  }

  Future<void> _openNote() async {
    final TaskNoteResult? result = await showTaskNoteSheet(
      context,
      initial: _description.text,
      taskId: widget.task?.id,
      noteLinks: _noteLinks,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _description.text = result.text;
      _noteLinks = result.noteLinks;
    });
  }

  /// False bila ada tautan yang gagal disimpan; tugasnya tetap tersimpan.
  Future<bool> _applyNoteLinks(String taskId) async {
    bool ok = true;
    for (final MapEntry<String, bool> link in _noteLinks.entries) {
      try {
        await ref
            .read(noteRepositoryProvider)
            .setTaskLink(link.key, taskId: taskId, linked: link.value);
      } on Object {
        ok = false;
      }
    }
    return ok;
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
      startTime: startTime,
      shiftedStart: shiftedStart,
      shiftedIsMorning:
          shiftedStart == null || window.wakeMinutes < AppConstants.noonMinutes,
    );
    if (!mounted) {
      return false;
    }
    switch (choice) {
      case SleepChoice.keep:
        await _recordConflict(SleepConflictAction.kept);
        return true;
      case SleepChoice.shift:
        await _recordConflict(SleepConflictAction.shifted);
        if (!mounted) {
          return false;
        }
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

  /// Mencatat pilihan geser atau tetap ke riwayat bentrok (OQ-P117). Gagal
  /// mencatat tidak boleh menggagalkan penyimpanan tugas.
  Future<void> _recordConflict(SleepConflictAction action) async {
    try {
      await ref.read(sleepConflictRepositoryProvider).record(action);
    } on Object {
      // Paling buruk hitungan di Statistik tidur kurang satu.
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
    final String? date = _dueDate;
    final bool badRepeat =
        date != null && RepeatField.endsBeforeStart(_repeat, date);
    setState(() {
      _repeatError = badRepeat ? AppTexts.repeatEndBeforeStart : null;
    });
    if (errors.hasAny || badRepeat) {
      setState(() {
        _errors = errors;
        _failed = false;
        if (badRepeat) {
          _moreOpen = true;
          _showRepeat = true;
        }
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
      isImportant: _assessmentDirty ? _important : null,
      isUrgent: _assessmentDirty ? _urgent : null,
      dueDate: _dueDate,
      dueTime: _dueTime,
      startTime: _dueDate == null ? null : _startTime,
      endTime: _dueDate == null || _startTime == null ? null : _endTime,
      estimateMinutes: TaskFormValidator.parseEstimate(_estimate.text),
      reminderOffsets: _dueDate == null ? null : _reminderOffsets,
      repeat: _repeatDirty ? (rule: _repeat) : null,
      subtasks: widget.task == null
          ? List<String>.unmodifiable(_subtasks)
          : const <String>[],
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
    } else if (_sleepAsked ||
        _attachments.staged.isNotEmpty ||
        _noteLinks.isNotEmpty) {
      // ID dibutuhkan untuk mengingat bahwa dialog jam tidur sudah ditanya,
      // mengantre lampiran, dan menghubungkan catatan ke tugas baru.
      savedId = await actions.createReturningId(draft);
      ok = savedId != null;
    } else {
      ok = await actions.create(draft);
    }
    bool attachmentsOk = true;
    bool noteLinksOk = true;
    bool assessmentOk = true;
    if (ok) {
      // `update` mengabaikan penilaian; tugas yang ada menyimpannya lewat
      // `setAssessment` (menurunkan prioritas dari kuadran, tenggat tetap).
      final bool? important = _important;
      final bool? urgent = _urgent;
      if (task != null &&
          _assessmentDirty &&
          important != null &&
          urgent != null) {
        assessmentOk = await ref
            .read(assessmentActionsProvider)
            .setAssessment(task.id, important: important, urgent: urgent);
      }
      await _rememberSleepPrompt(savedId);
      if (savedId != null && !_attachments.isEmpty) {
        attachmentsOk = await _applyAttachments(savedId);
      }
      if (savedId != null && _noteLinks.isNotEmpty) {
        noteLinksOk = await _applyNoteLinks(savedId);
      }
    }
    if (!mounted) {
      return;
    }
    if (ok) {
      final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
        context,
      );
      Navigator.of(
        context,
      ).pop(task == null ? TaskFormOutcome.created : TaskFormOutcome.updated);
      if (!assessmentOk) {
        messenger?.showSnackBar(
          const SnackBar(content: Text(AppTexts.errorGeneric)),
        );
      }
      if (!attachmentsOk) {
        messenger?.showSnackBar(
          const SnackBar(content: Text(AppTexts.attachmentsSomeNotSaved)),
        );
      }
      if (!noteLinksOk) {
        messenger?.showSnackBar(
          const SnackBar(content: Text(AppTexts.noteLinksNotSaved)),
        );
      }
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
      estimateMinutes: TaskFormValidator.parseEstimate(_estimate.text),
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
      message: RepeatRule.parse(task.repeatRule) == null
          ? AppTexts.deleteTaskBody
          : AppTexts.deleteRepeatingTaskBody,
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
    final DateTime now = ref.watch(clockProvider)();
    final bool showSplit = !isEdit && widget.prefill == null;
    Category? category;
    for (final Category c in categories) {
      if (c.id == _categoryId) {
        category = c;
      }
    }
    final bool remindOn =
        dueDate != null &&
        TaskReminderOptions.parse(_reminderOffsets).isNotEmpty;
    final String priorityLabel = TaskLabels.priority(_priority);
    final String dateLabel = dueDate == null
        ? AppTexts.chipDate
        : TaskLabels.shortFormDate(dueDate, now: now);
    final String timeLabel = dueTime == null
        ? AppTexts.chipTime
        : TaskLabels.time(dueTime);
    final String categoryLabel = category?.name ?? AppTexts.chipCategory;
    final String remindLabel = remindOn
        ? TaskReminderOptions.chipLabel(_reminderOffsets)
        : AppTexts.chipRemind;

    final List<Widget> mainChips = <Widget>[
      TaskFormChip(
        key: const Key('task_due_date_pill'),
        icon: RbIcons.calendar,
        label: dateLabel,
        semanticsLabel: dueDate == null
            ? AppTexts.chipDate
            : '${AppTexts.chipDate}, $dateLabel',
        selected: dueDate != null,
        onTap: _openDueSheet,
      ),
      TaskFormChip(
        key: const Key('task_due_time_pill'),
        icon: RbIcons.clock,
        label: timeLabel,
        semanticsLabel: dueTime == null
            ? AppTexts.chipTime
            : '${AppTexts.chipTime}, $timeLabel',
        selected: dueTime != null,
        onTap: _openDueSheet,
      ),
      TaskFormChip(
        key: const Key('task_priority_chip'),
        icon: RbIcons.flag,
        iconColor: _priorityColor(_priority),
        label: priorityLabel,
        semanticsLabel: AppTexts.priorityChipSemantics(priorityLabel),
        selected: true,
        onTap: _pickPriority,
      ),
      TaskFormChip(
        key: const Key('task_category_chip'),
        icon: category == null
            ? RbIcons.uncategorized
            : RbIcons.category(category.iconKey),
        label: categoryLabel,
        semanticsLabel: category == null
            ? AppTexts.chipCategory
            : '${AppTexts.chipCategory}, $categoryLabel',
        selected: category != null,
        onTap: () => _pickCategory(categories),
      ),
      TaskFormChip(
        key: const Key('task_remind_chip'),
        icon: RbIcons.bell,
        label: remindLabel,
        semanticsLabel: remindOn
            ? '${AppTexts.chipRemind}, $remindLabel'
            : AppTexts.chipRemind,
        selected: remindOn,
        onTap: _openDueSheet,
      ),
    ];

    // Subtugas, Lampiran, Estimasi, dan Catatan membuka sub-sheet sendiri
    // (mockup 10); Blok waktu hanya membuka bagiannya.
    final int? estimateMinutes = TaskFormValidator.parseEstimate(
      _estimate.text,
    );
    final List<Widget> detailChips = <Widget>[
      if (!isEdit)
        TaskFormChip(
          key: const Key('task_add_subtask_link'),
          icon: RbIcons.subtasks,
          label: _subtasks.isEmpty
              ? AppTexts.chipSubtasks
              : AppTexts.chipSubtasksCount(_subtasks.length),
          semanticsLabel: _subtasks.isEmpty
              ? AppTexts.chipSubtasks
              : '${AppTexts.chipSubtasks}, '
                    '${AppTexts.chipSubtasksCount(_subtasks.length)}',
          selected: _subtasks.isNotEmpty,
          onTap: _openSubtasks,
        ),
      TaskFormChip(
        key: const Key('task_attachments_chip'),
        icon: RbIcons.attachment,
        label: AppTexts.chipAttachments,
        selected: _attachmentCount > 0,
        onTap: _openAttachments,
      ),
      TaskFormChip(
        key: const Key('task_estimate_chip'),
        icon: RbIcons.estimate,
        label: estimateMinutes == null
            ? AppTexts.chipEstimate
            : TaskLabels.estimate(estimateMinutes),
        semanticsLabel: estimateMinutes == null
            ? AppTexts.chipEstimate
            : '${AppTexts.chipEstimate}, '
                  '${TaskLabels.estimate(estimateMinutes)}',
        selected: estimateMinutes != null,
        onTap: _openEstimate,
      ),
      TaskFormChip(
        key: const Key('task_note_chip'),
        icon: RbIcons.terms,
        label: AppTexts.chipNote,
        selected: _description.text.trim().isNotEmpty,
        onTap: _openNote,
      ),
      if (dueDate != null)
        TaskFormChip(
          key: const Key('task_block_chip'),
          icon: RbIcons.clock,
          label: AppTexts.chipTimeBlock,
          selected: _showBlock,
          onTap: () => setState(() => _showBlock = true),
        ),
      if (dueDate != null)
        TaskFormChip(
          key: const Key('task_repeat_chip'),
          icon: RbIcons.clock,
          label: switch (_repeat) {
            null => AppTexts.repeatLabel,
            final RepeatRule rule => RepeatField.freqLabel(rule.freq),
          },
          semanticsLabel: switch (_repeat) {
            null => AppTexts.repeatLabel,
            final RepeatRule rule =>
              '${AppTexts.repeatLabel}, ${RepeatField.freqLabel(rule.freq)}',
          },
          selected: _repeat != null,
          onTap: () => setState(() => _showRepeat = true),
        ),
    ];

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
          _ChipGrid(chips: mainChips, gap: space.sm),
          SizedBox(height: space.lg),
          Divider(height: 1, color: colors.hairline),
          _MoreToggle(
            open: _moreOpen,
            onTap: () => setState(() => _moreOpen = !_moreOpen),
          ),
          if (_moreOpen) ...<Widget>[
            SizedBox(height: space.xs),
            _ChipGrid(chips: detailChips, gap: space.sm),
            if (dueDate != null && _showBlock) ...<Widget>[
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
                    value: startTime == null
                        ? null
                        : TaskLabels.time(startTime),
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
            if (dueDate != null && _showRepeat) ...<Widget>[
              SizedBox(height: space.lg),
              RepeatField(
                rule: _repeat,
                start: dueDate,
                now: now,
                errorText: _repeatError,
                onChanged: (RepeatRule? rule) => setState(() {
                  _repeat = rule;
                  _repeatDirty = true;
                  _repeatError = null;
                }),
              ),
            ],
          ],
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
          SizedBox(height: space.lg),
          Divider(height: 1, color: colors.hairline),
          SizedBox(height: space.lg),
          // Tidak ditawarkan bila formulir ini dibuka dari Bagi dengan AI.
          if (showSplit) ...<Widget>[
            OutlinedButton.icon(
              key: const Key('task_split_button'),
              onPressed: _saving ? null : _openSplit,
              icon: const Icon(RbIcons.ai),
              label: const Text(AppTexts.splitTitle),
            ),
            SizedBox(height: space.sm),
          ],
          FilledButton(
            key: const Key('task_save_button'),
            onPressed: _saving ? null : _save,
            child: Text(_saving ? AppTexts.processing : AppTexts.saveTask),
          ),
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

/// Chip disusun dua kolom (mockup 10); satu baris memakai tinggi yang sama
/// agar tetap rapi saat teks membesar.
class _ChipGrid extends StatelessWidget {
  const _ChipGrid({required this.chips, required this.gap});

  final List<Widget> chips;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < chips.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: chips[i]),
                  SizedBox(width: gap),
                  Expanded(
                    child: i + 1 < chips.length
                        ? chips[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Baris pembuka "Detail tambahan" (subtugas, estimasi, catatan, blok waktu).
class _MoreToggle extends StatelessWidget {
  const _MoreToggle({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;

    return Semantics(
      button: true,
      expanded: open,
      label: AppTexts.formMoreDetails,
      hint: AppTexts.formMoreDetailsHint,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: const Key('task_more_toggle'),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  AppTexts.formMoreDetails,
                  style: text.body.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                open ? RbIcons.collapse : RbIcons.expand,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ],
          ),
        ),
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
