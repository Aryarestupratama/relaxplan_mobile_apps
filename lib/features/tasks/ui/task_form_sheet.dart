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
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_form_actions.dart';
import 'package:relaxplan/features/attachments/state/attachment_providers.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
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
import 'package:relaxplan/features/tasks/state/subtask_actions.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_form_validation.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/repeat_field.dart';
import 'package:relaxplan/features/tasks/ui/subtask_add_field.dart';
import 'package:relaxplan/features/tasks/ui/subtask_row.dart';
import 'package:relaxplan/features/tasks/ui/task_choice_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_due_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_estimate_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_form_parts.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_note_links_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_note_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';
import 'package:relaxplan/features/tasks/ui/task_series_scope_dialog.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_subtasks_sheet.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';
import 'package:relaxplan/shared/widgets/time_wheel_dialog.dart';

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
    showDragHandle: false,
    builder: (sheetContext) => TaskFormSheet(task: task, prefill: prefill),
  );
}

/// Isi formulir tugas (mockup 10) dalam dua mode: sheet ringkas dan layar
/// penuh. Atribut diisi lewat deretan ikon; mode penuh juga menampilkan
/// daftar subtugas, lampiran, estimasi, dan catatan. Ubah tugas dibuka penuh
/// dengan status dan hapus.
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

  /// Mode layar penuh; ubah tugas langsung penuh (ada status dan hapus).
  late bool _full;
  final ScrollController _iconScroll = ScrollController();
  late bool _showBlock;
  late RepeatRule? _repeat;
  bool _repeatDirty = false;
  final List<String> _subtasks = <String>[];
  TaskFormErrors _errors = const TaskFormErrors();
  bool _saving = false;
  bool _saved = false;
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
    _full = task != null;
    // Ubah tugas menampilkan jam blok di ringkasan; isiannya dibuka lewat ikon.
    _showBlock = task == null && (_startTime != null || _endTime != null);
    _repeat = RepeatRule.parse(task?.repeatRule);
    // Menjaga pengaturan tetap termuat untuk dialog jam tidur (FR-P026).
    ref.listenManual<AsyncValue<SettingsRow>>(
      settingsProvider,
      (previous, next) {},
    );
    if (task != null) {
      unawaited(_loadAttachments(task.id));
    }
  }

  /// Lampiran tersimpan untuk daftar di mode penuh.
  Future<void> _loadAttachments(String taskId) async {
    try {
      final List<Attachment> list = await ref
          .read(attachmentRepositoryProvider)
          .watchForOwner(AttachmentOwner.task, taskId)
          .first;
      if (mounted) {
        setState(() => _savedAttachments = list);
      }
    } on Object {
      // Daftar tetap bisa dibuka lewat ikon Lampiran.
    }
  }

  void _removeSaved(String id) {
    setState(() {
      _attachments = AttachmentSelection(
        staged: _attachments.staged,
        removedIds: <String>{..._attachments.removedIds, id},
        stagedLinks: _attachments.stagedLinks,
        removedLinkIds: _attachments.removedLinkIds,
      );
    });
  }

  void _removeStaged(StagedAttachment file) {
    setState(() {
      _attachments = AttachmentSelection(
        staged: <StagedAttachment>[
          for (final StagedAttachment s in _attachments.staged)
            if (s != file) s,
        ],
        removedIds: _attachments.removedIds,
        stagedLinks: _attachments.stagedLinks,
        removedLinkIds: _attachments.removedLinkIds,
      );
    });
  }

  @override
  void dispose() {
    _iconScroll.dispose();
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
      repeat: _repeat,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _dueDate = result.date;
      _dueTime = result.time;
      _reminderOffsets = result.offsets;
      if (result.repeatChanged) {
        _repeat = result.repeat;
        _repeatDirty = true;
      }
      if (result.date == null) {
        // Blok waktu hanya berarti bila tanggal ada (Schema ENT-P03).
        _startTime = null;
        _endTime = null;
        _showBlock = false;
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
    if (method == SettingsChoices.priorityMatrix) {
      await _assessPriority();
    } else {
      await _pickLevel();
    }
  }

  Future<void> _assessPriority() async {
    final ImportanceChoice? result = await showImportanceSheet(
      context,
      initialImportant: _important,
      initialUrgent: _urgent,
    );
    if (result == null || !mounted) {
      return;
    }
    if (result.useLevels) {
      await _pickLevel();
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
    final TaskPriorityResult? result = await showTaskPrioritySheet(
      context,
      selected: _priority,
    );
    if (result == null || !mounted) {
      return;
    }
    if (result.assess) {
      await _assessPriority();
      return;
    }
    if (result.priority == _priority) {
      return;
    }
    // Memilih level untuk tugas ini saja: penilaian awal tugas dipertahankan
    // dan perubahan penilaian di formulir ini dibuang.
    setState(() {
      _priority = result.priority;
      _important = widget.task?.isImportant;
      _urgent = widget.task?.isUrgent;
      _assessmentDirty = false;
    });
  }

  Future<void> _pickCategory() async {
    final ({String? id})? result = await showTaskCategorySheet(
      context,
      selected: _categoryId,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() => _categoryId = result.id);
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
    final TimeOfDay? picked = await showTimeWheel(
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
      savedAttachments: _savedAttachments,
      attachments: _attachments,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _description.text = result.text;
      _noteLinks = result.noteLinks;
      _attachments = result.attachments;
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
    if (_sleepAsked ||
        startTime == null ||
        widget.task?.status == TaskStatus.done) {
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

  TaskDraft _draft({TaskSeriesScope? seriesScope}) {
    return TaskDraft(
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
      seriesScope: seriesScope,
    );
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
        if (errors.timeBlock != null) {
          _showBlock = true;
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
    final TaskDraft edited = _draft();
    final Task? task = widget.task;
    TaskSeriesScope? scope;
    if (task != null &&
        RepeatRule.parse(task.repeatRule) != null &&
        edited.changesSeries(
          title: task.title,
          description: task.description,
          categoryId: task.categoryId,
          priority: task.priority,
          dueTime: task.dueTime,
          startTime: task.startTime,
          endTime: task.endTime,
          estimateMinutes: task.estimateMinutes,
          reminderOffsets: task.reminderOffsets,
          repeatRule: task.repeatRule,
        )) {
      scope = await showTaskSeriesScopeDialog(context);
      if (scope == null || !mounted) {
        return;
      }
    }
    setState(() {
      _errors = const TaskFormErrors();
      _saving = true;
      _failed = false;
    });

    final TaskDraft draft = _draft(seriesScope: scope);
    final TaskActions actions = ref.read(taskActionsProvider);
    String? savedId = task?.id;
    final bool ok;
    if (task != null) {
      ok = await actions.update(task.id, draft);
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
      if (!RbMotion.reduced(context)) {
        setState(() => _saved = true);
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
      }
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
      confirmLabel: AppTexts.deleteTask,
      destructive: true,
      stacked: true,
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

  /// Subtugas tugas tersimpan langsung ditulis (seperti di Detail tugas).
  Future<void> _addSavedSubtask(String taskId) {
    return showTaskSubSheet<void>(
      context,
      builder: (sheetContext) => TaskSubSheetScaffold(
        title: AppTexts.addSubtask,
        onDone: () => Navigator.of(sheetContext).pop(),
        backKey: const Key('task_edit_subtask_back'),
        doneKey: const Key('task_edit_subtask_done'),
        child: SubtaskAddField(taskId: taskId),
      ),
    );
  }

  Future<void> _toggleSubtask(Subtask subtask) async {
    final bool ok = await ref
        .read(subtaskActionsProvider)
        .setDone(subtask.id, done: !subtask.done);
    if (!ok && mounted) {
      setState(() => _failed = true);
    }
  }

  Future<void> _deleteSubtask(Subtask subtask) async {
    final SubtaskActions actions = ref.read(subtaskActionsProvider);
    final bool confirmed = await AppConfirmDialog.show(
      context,
      title: AppTexts.deleteSubtask(subtask.title),
      message: AppTexts.deleteSubtaskBody,
      confirmLabel: AppTexts.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final bool ok = await actions.delete(subtask.id);
    if (!ok && mounted) {
      setState(() => _failed = true);
    }
  }

  void _removeSavedLink(String id) {
    setState(() {
      _attachments = AttachmentSelection(
        staged: _attachments.staged,
        removedIds: _attachments.removedIds,
        stagedLinks: _attachments.stagedLinks,
        removedLinkIds: <String>{..._attachments.removedLinkIds, id},
      );
    });
  }

  void _removeStagedLink(StagedLink link) {
    setState(() {
      _attachments = AttachmentSelection(
        staged: _attachments.staged,
        removedIds: _attachments.removedIds,
        stagedLinks: <StagedLink>[
          for (final StagedLink l in _attachments.stagedLinks)
            if (l != link) l,
        ],
        removedLinkIds: _attachments.removedLinkIds,
      );
    });
  }

  Future<void> _changeStudyNotes() async {
    final Map<String, bool>? result = await showTaskNoteLinksSheet(
      context,
      taskId: widget.task?.id,
      changes: _noteLinks,
    );
    if (result != null && mounted) {
      setState(() => _noteLinks = result);
    }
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
    final String? taskId = widget.task?.id;
    final List<Subtask> savedSubtasks = taskId == null
        ? const <Subtask>[]
        : ref.watch(subtasksOfTaskProvider(taskId)).value ?? const <Subtask>[];
    final List<AttachmentLink> savedLinks = <AttachmentLink>[
      if (taskId != null)
        for (final AttachmentLink l
            in ref
                    .watch(
                      linksForOwnerProvider((
                        type: AttachmentOwner.task,
                        id: taskId,
                      )),
                    )
                    .value ??
                const <AttachmentLink>[])
          if (!_attachments.removedLinkIds.contains(l.id)) l,
    ];
    final List<Note> studyNotes = <Note>[
      if (taskId != null || _noteLinks.isNotEmpty)
        for (final Note n in ref.watch(notesProvider).value ?? const <Note>[])
          if (_noteLinks[n.id] ?? (taskId != null && n.taskId == taskId)) n,
    ];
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

    // Subtugas, Lampiran, Estimasi, dan Catatan membuka sub-sheet sendiri;
    // Blok waktu dan Ulangi membuka bagiannya.
    final int? estimateMinutes = TaskFormValidator.parseEstimate(
      _estimate.text,
    );
    final RepeatRule? repeat = _repeat;
    final String description = _description.text.trim();
    final List<Widget> icons = <Widget>[
      TaskFormIcon(
        key: const Key('task_due_date_pill'),
        icon: RbIcons.calendar,
        label: dueDate == null
            ? AppTexts.chipDate
            : '${AppTexts.chipDate}, $dateLabel',
        selected: dueDate != null,
        onTap: _openDueSheet,
      ),
      TaskFormIcon(
        key: const Key('task_priority_chip'),
        icon: RbIcons.flag,
        iconColor: _priorityColor(_priority),
        label: AppTexts.priorityChipSemantics(priorityLabel),
        selected: true,
        onTap: _pickPriority,
      ),
      TaskFormIcon(
        key: const Key('task_category_chip'),
        icon: category == null
            ? RbIcons.uncategorized
            : RbIcons.category(category.iconKey),
        label: category == null
            ? AppTexts.chipCategory
            : '${AppTexts.chipCategory}, ${category.name}',
        selected: category != null,
        onTap: _pickCategory,
      ),
      TaskFormIcon(
        key: const Key('task_add_subtask_link'),
        icon: RbIcons.subtasks,
        label: _subtasks.isEmpty
            ? AppTexts.chipSubtasks
            : '${AppTexts.chipSubtasks}, '
                  '${AppTexts.chipSubtasksCount(_subtasks.length)}',
        selected: _subtasks.isNotEmpty || savedSubtasks.isNotEmpty,
        onTap: taskId == null ? _openSubtasks : () => _addSavedSubtask(taskId),
      ),
      TaskFormIcon(
        key: const Key('task_attachments_chip'),
        icon: RbIcons.attachment,
        label: AppTexts.chipAttachments,
        selected: _attachmentCount > 0,
        onTap: _openAttachments,
      ),
      TaskFormIcon(
        key: const Key('task_estimate_chip'),
        icon: RbIcons.estimate,
        label: estimateMinutes == null
            ? AppTexts.chipEstimate
            : '${AppTexts.chipEstimate}, '
                  '${TaskLabels.estimate(estimateMinutes)}',
        selected: estimateMinutes != null,
        onTap: _openEstimate,
      ),
      TaskFormIcon(
        key: const Key('task_note_chip'),
        icon: RbIcons.terms,
        label: AppTexts.chipNote,
        selected: description.isNotEmpty,
        onTap: _openNote,
      ),
      if (dueDate != null) ...<Widget>[
        TaskFormIcon(
          key: const Key('task_block_chip'),
          icon: RbIcons.clock,
          label: AppTexts.chipTimeBlock,
          selected: _showBlock,
          onTap: () => setState(() => _showBlock = true),
        ),
      ],
    ];

    final List<Widget> meta = <Widget>[
      if (dueDate != null)
        TaskFormMeta(
          icon: RbIcons.calendar,
          text: dueTime == null
              ? dateLabel
              : '$dateLabel · ${TaskLabels.time(dueTime)}',
        ),
      if (repeat != null)
        TaskFormMeta(
          icon: RbIcons.statCycle,
          text: RepeatField.freqLabel(repeat.freq),
        ),
      if (remindOn)
        TaskFormMeta(
          icon: RbIcons.bell,
          text: TaskReminderOptions.chipLabel(_reminderOffsets),
        ),
      if (!_full && _subtasks.isNotEmpty)
        TaskFormMeta(
          icon: RbIcons.subtasks,
          text: AppTexts.chipSubtasksCount(_subtasks.length),
        ),
    ];

    final List<Attachment> savedFiles = <Attachment>[
      for (final Attachment a in _savedAttachments)
        if (!_attachments.removedIds.contains(a.id)) a,
    ];

    final String notSet = AppTexts.dueSheetNoTime;
    final int attachmentTotal =
        savedFiles.length +
        _attachments.staged.length +
        savedLinks.length +
        _attachments.stagedLinks.length;

    final Widget saveButton = TapShrink(
      child: FilledButton(
        key: const Key('task_save_button'),
        style: const ButtonStyle(
          minimumSize: WidgetStatePropertyAll<Size>(
            Size(RbSize.touchTarget * 2, RbSize.touchTarget),
          ),
        ),
        onPressed: _saving ? null : _save,
        child: AnimatedSwitcher(
          duration: RbMotion.resolve(context, RbMotion.normal),
          transitionBuilder: (Widget c, Animation<double> a) =>
              ScaleTransition(scale: a, child: c),
          child: _saved
              ? DrawnCheck(color: colors.primary, semanticsLabel: 'Tersimpan')
              : Text(
                  _saving
                      ? AppTexts.processing
                      : (isEdit ? AppTexts.saveTaskChanges : AppTexts.saveTask),
                ),
        ),
      ),
    );
    // Tidak ditawarkan bila formulir ini dibuka dari Bagi dengan AI.
    Widget? splitButton;
    if (showSplit) {
      const Key key = Key('task_split_button');
      const Icon icon = Icon(RbIcons.ai);
      const Text label = Text(AppTexts.splitTitle);
      final VoidCallback? onPressed = _saving ? null : _openSplit;
      splitButton = _full
          ? TapShrink(
              child: OutlinedButton.icon(
                key: key,
                style: ButtonStyle(
                  minimumSize: const WidgetStatePropertyAll<Size>(
                    Size(RbSize.touchTarget, RbSize.touchTarget),
                  ),
                  padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
                    EdgeInsets.symmetric(horizontal: space.md),
                  ),
                  side: WidgetStatePropertyAll<BorderSide>(
                    BorderSide(color: colors.inputBorder),
                  ),
                ),
                onPressed: onPressed,
                icon: icon,
                label: label,
              ),
            )
          : TextButton.icon(
              key: key,
              onPressed: onPressed,
              icon: icon,
              label: label,
            );
    }

    final EdgeInsets side = EdgeInsets.symmetric(
      horizontal: space.screenPadding,
    );

    final List<Widget> blockSection = <Widget>[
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
                    style: context.rbText.small.copyWith(color: colors.danger),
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
    ];

    final Widget? errorAlert = !_failed
        ? null
        : Padding(
            padding: EdgeInsets.only(bottom: space.lg),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.errorGeneric,
              onRetry: isEdit ? null : _save,
            ),
          );

    final Widget titleField = TaskFormTitleField(
      key: const Key('task_title_field'),
      controller: _title,
      large: _full,
      autofocus: !isEdit && widget.prefill == null,
      errorText: _errors.title,
    );

    // Mode ringkas: deretan ikon dan ringkasan isian.
    final Widget compactBody = SingleChildScrollView(
      padding: side.copyWith(top: space.sm, bottom: space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ?errorAlert,
          titleField,
          SizedBox(height: space.md),
          Row(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  controller: _iconScroll,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (final Widget icon in icons)
                        Padding(
                          padding: EdgeInsets.only(right: space.xs),
                          child: icon,
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const Key('task_icons_more'),
                tooltip: AppTexts.formMoreDetails,
                onPressed: () {
                  if (_iconScroll.hasClients) {
                    _iconScroll.jumpTo(_iconScroll.position.maxScrollExtent);
                  }
                },
                icon: Icon(RbIcons.chevronRight, color: colors.primary),
              ),
            ],
          ),
          if (meta.isNotEmpty) ...<Widget>[
            SizedBox(height: space.sm),
            Wrap(spacing: space.md, runSpacing: space.xs, children: meta),
          ],
          if (dueDate != null && _showBlock) ...<Widget>[
            SizedBox(height: space.lg),
            ...blockSection,
          ],
        ],
      ),
    );

    // Mode penuh: nama tugas di atas putih, sisanya kartu di atas abu muda.
    Widget fullBody() {
      final String? due = dueDate == null
          ? null
          : <String>[
              dateLabel,
              if (dueTime != null) TaskLabels.time(dueTime),
            ].join(', ');
      final String? block = startTime == null
          ? null
          : <String>[
              TaskLabels.time(startTime),
              if (endTime != null) TaskLabels.time(endTime),
            ].join(' - ');
      final Category? picked = category;

      return ColoredBox(
        color: colors.surfaceAlt,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(
                color: colors.card,
                child: Padding(
                  padding: side.copyWith(bottom: space.sm),
                  child: titleField,
                ),
              ),
              Padding(
                padding: EdgeInsets.all(space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ?errorAlert,
                    TaskFormGroup(
                      divided: true,
                      children: <Widget>[
                        TaskFormOptionRow(
                          key: const Key('task_due_date_pill'),
                          icon: RbIcons.calendar,
                          label: AppTexts.formScheduleLabel,
                          value: due == null
                              ? notSet
                              : block == null
                              ? due
                              : '$dateLabel, $block',
                          onTap: _openDueSheet,
                        ),
                        TaskFormOptionRow(
                          key: const Key('task_reminder_row'),
                          icon: RbIcons.bell,
                          label: AppTexts.formReminderLabel,
                          value: dueDate == null
                              ? notSet
                              : remindOn
                              ? TaskReminderOptions.chipLabel(_reminderOffsets)
                              : AppTexts.formReminderDefault,
                          onTap: _openDueSheet,
                        ),
                        TaskFormOptionRow(
                          key: const Key('task_repeat_row'),
                          icon: RbIcons.repeat,
                          label: AppTexts.repeatLabel,
                          value: repeat == null
                              ? AppTexts.repeatNone
                              : RepeatField.freqLabel(repeat.freq),
                          onTap: _openDueSheet,
                        ),
                        TaskFormOptionRow(
                          key: const Key('task_priority_chip'),
                          icon: RbIcons.flag,
                          label: AppTexts.priorityLabel,
                          value: priorityLabel,
                          leading: Icon(
                            RbIcons.flagFilled,
                            size: RbSize.iconStatus,
                            color: _priorityColor(_priority),
                          ),
                          onTap: _pickPriority,
                        ),
                        TaskFormOptionRow(
                          key: const Key('task_category_chip'),
                          icon: RbIcons.uncategorized,
                          label: AppTexts.categoryLabel,
                          value: picked?.name ?? notSet,
                          leading: picked == null
                              ? null
                              : Icon(
                                  Icons.circle,
                                  size: RbSize.categoryDot,
                                  color: colors.categoryDot(picked.colorKey),
                                ),
                          onTap: _pickCategory,
                        ),
                        KeyedSubtree(
                          key: estimateMinutes == null
                              ? null
                              : const Key('task_estimate_section'),
                          child: TaskFormOptionRow(
                            key: const Key('task_estimate_chip'),
                            icon: RbIcons.estimate,
                            label: AppTexts.chipEstimate,
                            value: estimateMinutes == null
                                ? notSet
                                : TaskLabels.estimate(estimateMinutes),
                            onTap: _openEstimate,
                          ),
                        ),
                        if (dueDate != null)
                          TaskFormOptionRow(
                            key: const Key('task_block_chip'),
                            icon: RbIcons.clock,
                            label: AppTexts.chipTimeBlock,
                            value: block ?? notSet,
                            onTap: () => setState(() => _showBlock = true),
                          ),
                      ],
                    ),
                    if (dueDate != null && _showBlock)
                      TaskFormGroup(
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: space.lg,
                              vertical: space.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: blockSection,
                            ),
                          ),
                        ],
                      ),
                    TaskFormGroup(
                      divided: true,
                      title: AppTexts.chipSubtasks,
                      count: taskId == null
                          ? _subtasks.length
                          : savedSubtasks.length,
                      children: <Widget>[
                        if (taskId == null && _subtasks.isNotEmpty)
                          ReorderableListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            buildDefaultDragHandles: false,
                            itemCount: _subtasks.length,
                            onReorderItem: (int from, int to) => setState(() {
                              final String item = _subtasks.removeAt(from);
                              _subtasks.insert(to, item);
                            }),
                            itemBuilder: (context, i) => TaskFormSubtaskRow(
                              key: ValueKey<String>('subtask_$i'),
                              index: i,
                              title: _subtasks[i],
                              onTap: _openSubtasks,
                            ),
                          ),
                        for (final Subtask s in savedSubtasks)
                          Padding(
                            key: ValueKey<String>('task_edit_subtask_${s.id}'),
                            padding: EdgeInsets.symmetric(horizontal: space.sm),
                            child: SubtaskRow(
                              subtask: s,
                              onToggle: () => _toggleSubtask(s),
                              onDelete: () => _deleteSubtask(s),
                            ),
                          ),
                        TaskFormAddRow(
                          key: const Key('task_inline_add_subtask'),
                          label: AppTexts.addSubtask,
                          onTap: taskId == null
                              ? _openSubtasks
                              : () => _addSavedSubtask(taskId),
                        ),
                      ],
                    ),
                    TaskFormGroup(
                      divided: true,
                      title: AppTexts.chipAttachments,
                      count: attachmentTotal,
                      children: <Widget>[
                        for (final Attachment a in savedFiles)
                          TaskFormFileRow(
                            name: a.originalName,
                            detail: AttachmentLabels.size(a.sizeBytes),
                            onRemove: () => _removeSaved(a.id),
                          ),
                        for (final StagedAttachment f in _attachments.staged)
                          TaskFormFileRow(
                            name: f.name,
                            detail: AttachmentLabels.size(f.sizeBytes),
                            onRemove: () => _removeStaged(f),
                          ),
                        for (final AttachmentLink l in savedLinks)
                          TaskFormFileRow(
                            icon: RbIcons.noteLink,
                            name: l.description,
                            detail: AttachmentLabels.linkDisplay(l.url),
                            onRemove: () => _removeSavedLink(l.id),
                          ),
                        for (final StagedLink l in _attachments.stagedLinks)
                          TaskFormFileRow(
                            icon: RbIcons.noteLink,
                            name: l.description,
                            detail: AttachmentLabels.linkDisplay(l.url),
                            onRemove: () => _removeStagedLink(l),
                          ),
                        TaskFormAddRow(
                          key: const Key('task_attachments_chip'),
                          label: AppTexts.formAddAttachment,
                          onTap: _openAttachments,
                        ),
                      ],
                    ),
                    TaskFormGroup(
                      children: <Widget>[
                        TaskFormNoteRow(
                          key: const Key('task_note_chip'),
                          text: description,
                          onTap: _openNote,
                        ),
                      ],
                    ),
                    if (studyNotes.isNotEmpty)
                      TaskFormGroup(
                        divided: true,
                        title: AppTexts.studyNotesSection,
                        children: <Widget>[
                          for (final Note n in studyNotes)
                            TaskFormStudyNoteRow(
                              topic: n.topic,
                              date: TaskLabels.dayMonth(n.noteDate),
                              onTap: _changeStudyNotes,
                            ),
                        ],
                      ),
                    if (isEdit)
                      TaskFormGroup(
                        children: <Widget>[
                          TextButton.icon(
                            key: const Key('task_delete_button'),
                            style: TextButton.styleFrom(
                              foregroundColor: colors.danger,
                              alignment: AlignmentDirectional.centerStart,
                              padding: EdgeInsets.symmetric(
                                horizontal: space.lg,
                              ),
                              minimumSize: const Size.fromHeight(
                                RbSize.touchTarget,
                              ),
                              shape: const RoundedRectangleBorder(),
                            ),
                            onPressed: _saving ? null : _delete,
                            icon: const Icon(
                              RbIcons.delete,
                              size: RbSize.iconSmall,
                            ),
                            label: const Text(AppTexts.deleteTask),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Tinggi sheet berubah mulus saat beralih ringkas dan layar penuh.
    return AnimatedSize(
      duration: RbMotion.resolve(context, RbMotion.appearShort),
      curve: RbMotion.appear,
      alignment: Alignment.topCenter,
      child: SizedBox(
        // Dibatasi oleh tinggi sheet yang tersedia.
        height: _full ? MediaQuery.sizeOf(context).height : null,
        child: Column(
          mainAxisSize: _full ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!_full) const TaskFormDragHandle(),
            if (_full) SizedBox(height: space.sm),
            TaskFormHeader(
              title: isEdit ? AppTexts.editTask : AppTexts.addTask,
              full: _full,
              onToggle: isEdit ? null : () => setState(() => _full = !_full),
            ),
            Flexible(
              fit: _full ? FlexFit.tight : FlexFit.loose,
              child: _full ? fullBody() : compactBody,
            ),
            Padding(
              padding: side.copyWith(top: space.sm, bottom: space.md),
              child: isEdit
                  ? Row(
                      children: <Widget>[
                        TapShrink(
                          child: OutlinedButton(
                            key: const Key('task_cancel_button'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(
                                RbSize.touchTarget * 2,
                                RbSize.touchTarget,
                              ),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(AppTexts.cancel),
                          ),
                        ),
                        SizedBox(width: space.md),
                        Expanded(child: saveButton),
                      ],
                    )
                  : _full
                  ? Row(
                      children: <Widget>[
                        if (splitButton != null) ...<Widget>[
                          Expanded(child: splitButton),
                          SizedBox(width: space.md),
                        ],
                        Expanded(child: saveButton),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(child: splitButton ?? const SizedBox.shrink()),
                        saveButton,
                      ],
                    ),
            ),
          ],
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
