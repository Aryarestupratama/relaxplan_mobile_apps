/// Satu bagian (satu hari) yang akan menjadi satu tugas saat diterapkan.
class PlanPartDraft {
  const PlanPartDraft({
    required this.date,
    required this.portionPercent,
    required this.minutes,
    required this.title,
    required this.description,
    this.startTime,
    this.endTime,
  });

  /// `YYYY-MM-DD` mengambang (ADR-P05).
  final String date;
  final int portionPercent;
  final int minutes;
  final String title;

  /// `null` bila kosong.
  final String? description;

  /// Jam blok `HH:mm` mengambang; `null` keduanya bila tanpa jam belajar
  /// favorit. Tugas hasil memakai jam selesai sebagai jam tenggat supaya
  /// pengingat dihitung dari jam selesai blok (OQ-P80).
  final String? startTime;
  final String? endTime;
}

/// Isi satu rencana yang diterapkan: baris `plan` dan bagian-bagiannya
/// (Schema ENT-P02, ENT-P03). Sudah final; tidak ada validasi di sini
/// (dibangun dari pratinjau yang sudah seimbang, server tetap memvalidasi).
class PlanDraft {
  const PlanDraft({
    required this.title,
    required this.categoryId,
    required this.startDate,
    required this.endDate,
    required this.minutesPerDay,
    required this.skipWeekdays,
    required this.methodKey,
    required this.aiText,
    required this.parts,
    this.reminderOffsets,
  });

  final String title;
  final String? categoryId;
  final String startDate;
  final String endDate;
  final int minutesPerDay;

  /// Hari ISO 1..7 dipisah koma, atau `null` bila tidak ada.
  final String? skipWeekdays;
  final String methodKey;
  final bool aiText;

  /// Pengingat tiap tugas hasil (menit sebelum jam selesai, dipisah koma,
  /// Schema ENT-P05); `null` mengikuti pengaturan global.
  final String? reminderOffsets;

  /// Terurut menurut tanggal; bagian ke-`i` menjadi `plan_part = i + 1`.
  final List<PlanPartDraft> parts;
}
