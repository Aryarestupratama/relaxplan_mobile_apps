import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Cakupan ubah tugas berulang.
enum TaskSeriesScope { all, following }

/// Isian formulir tugas. Validasi tampilan ada di layar (TASK-P032); server
/// tetap memvalidasi (RULE-P023).
class TaskDraft {
  const TaskDraft({
    required this.title,
    this.description,
    this.categoryId,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.dueTime,
    this.startTime,
    this.endTime,
    this.estimateMinutes,
    this.reminderOffsets,
    this.repeat,
    this.isImportant,
    this.isUrgent,
    this.subtasks = const <String>[],
    this.seriesScope,
  });

  final String title;
  final String? description;
  final String? categoryId;
  final int priority;

  /// `YYYY-MM-DD` mengambang.
  final String? dueDate;

  /// `HH:mm` mengambang; diabaikan bila [dueDate] kosong (Schema ENT-P03).
  final String? dueTime;

  /// Blok waktu pada hari [dueDate] (TASK-P072), `HH:mm` mengambang.
  /// Diabaikan bila [dueDate] kosong; [endTime] diabaikan bila [startTime]
  /// kosong (Schema ENT-P03).
  final String? startTime;
  final String? endTime;
  final int? estimateMinutes;

  /// Selisih pengingat tugas ini (menit sebelum tenggat, dipisah koma); null
  /// mengikuti pengaturan global. Diabaikan bila [dueDate] kosong.
  final String? reminderOffsets;

  /// Perubahan pengulangan (FR-P056); null = biarkan yang tersimpan, `rule`
  /// null = tidak berulang. Diabaikan bila [dueDate] kosong.
  final ({RepeatRule? rule})? repeat;

  /// Penilaian Eisenhower tugas baru (FR-P040a); kosong = belum dinilai.
  /// Hanya dipakai oleh `TaskRepository.create`; `update` mengabaikannya agar
  /// menyimpan formulir tidak menghapus penilaian. Penilaian tugas yang ada
  /// diubah lewat `TaskRepository.setAssessment`.
  final bool? isImportant;
  final bool? isUrgent;

  /// Nama subtugas yang dibuat bersama tugas baru (mockup 8). Hanya dipakai
  /// oleh `TaskRepository.create`; `update` mengabaikannya (subtugas tugas
  /// yang ada dikelola di Detail tugas).
  final List<String> subtasks;

  /// Kemunculan lain yang ikut diubah oleh `TaskRepository.update`; null =
  /// hanya tugas ini.
  final TaskSeriesScope? seriesScope;

  /// True bila ada isian yang bisa diteruskan ke kemunculan lain. Tenggat,
  /// penilaian, dan subtugas milik tiap kemunculan.
  bool changesSeries({
    required String title,
    required String? description,
    required String? categoryId,
    required int priority,
    required String? dueTime,
    required String? startTime,
    required String? endTime,
    required int? estimateMinutes,
    required String? reminderOffsets,
    required String? repeatRule,
  }) {
    String? clean(String? text) {
      final String? trimmed = text?.trim();
      return trimmed == null || trimmed.isEmpty ? null : trimmed;
    }

    final ({RepeatRule? rule})? edited = repeat;
    return this.title.trim() != title ||
        clean(this.description) != description ||
        this.categoryId != categoryId ||
        this.priority != priority ||
        this.dueTime != dueTime ||
        this.startTime != startTime ||
        this.endTime != endTime ||
        this.estimateMinutes != estimateMinutes ||
        clean(this.reminderOffsets) != reminderOffsets ||
        (edited != null &&
            edited.rule?.encode() != RepeatRule.parse(repeatRule)?.encode());
  }
}
