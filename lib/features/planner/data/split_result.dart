import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';

/// Satu hari pada usulan pembagian.
class SplitItem {
  const SplitItem({
    required this.date,
    required this.portionPercent,
    required this.minutes,
    required this.title,
    required this.description,
    this.startTime,
    this.endTime,
  });

  static SplitItem? tryParse(Object? value) {
    if (value is! JsonMap) {
      return null;
    }
    final Object? date = value['date'];
    final Object? portion = value['portion_percent'];
    final Object? minutes = value['minutes'];
    final Object? title = value['title'];
    final Object? description = value['description'];
    final Object? startTime = value['start_time'];
    final Object? endTime = value['end_time'];
    if (date is! String ||
        FloatingTime.parseDate(date) == null ||
        portion is! int ||
        minutes is! int ||
        title is! String ||
        title.trim().isEmpty ||
        !_validBlock(startTime, endTime)) {
      return null;
    }
    return SplitItem(
      date: date,
      portionPercent: portion,
      minutes: minutes,
      title: title,
      description: description is String ? description : '',
      startTime: startTime as String?,
      endTime: endTime as String?,
    );
  }

  /// Jam harus kosong keduanya, atau `HH:mm` keduanya dengan selesai setelah
  /// mulai (server selalu mengirim keduanya, atau tidak sama sekali).
  static bool _validBlock(Object? start, Object? end) {
    if (start == null && end == null) {
      return true;
    }
    if (start is! String || end is! String) {
      return false;
    }
    final ({int hour, int minute})? from = FloatingTime.parseTime(start);
    final ({int hour, int minute})? to = FloatingTime.parseTime(end);
    if (from == null || to == null) {
      return false;
    }
    return to.hour * 60 + to.minute > from.hour * 60 + from.minute;
  }

  /// `YYYY-MM-DD`. Dipakai apa adanya: server dapat memotong tanggal mulai.
  final String date;
  final int portionPercent;
  final int minutes;
  final String title;
  final String description;

  /// Jam blok `HH:mm` mengambang; `null` keduanya bila tanpa jam belajar
  /// favorit.
  final String? startTime;
  final String? endTime;

  /// Salinan untuk pratinjau yang dapat diedit (FR-P014). Pengguna mengubah
  /// tanggal, porsi, dan jam; menit ikut porsi lewat `SplitPreview`.
  /// [startTime] dan [endTime] hanya diganti oleh `SplitPreview`.
  SplitItem copyWith({
    String? date,
    int? portionPercent,
    int? minutes,
    String? startTime,
    String? endTime,
  }) {
    return SplitItem(
      date: date ?? this.date,
      portionPercent: portionPercent ?? this.portionPercent,
      minutes: minutes ?? this.minutes,
      title: title,
      description: description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

/// Jawaban `POST /relaxplan/split`. Hanya hidup di memori sampai
/// diterapkan (Architecture 6.2).
class SplitResult {
  const SplitResult({
    required this.method,
    required this.aiText,
    required this.items,
    required this.skippedDates,
    required this.remainingToday,
    this.preferredPeriod,
    this.estimateShortfallMinutes,
  });

  /// `null` bila bentuknya tidak sesuai kontrak.
  static SplitResult? tryParse(JsonMap data) {
    final Object? method = data['method'];
    final Object? aiText = data['ai_text'];
    final Object? rawItems = data['items'];
    final Object? rawSkipped = data['skipped'];
    final Object? remaining = data['remaining_today'];
    // Server lama tidak mengirim kolom ini; nilai selain bilangan positif
    // dianggap tanpa peringatan.
    final Object? shortfall = data['estimate_shortfall_minutes'];
    if (method is! String ||
        aiText is! bool ||
        rawItems is! List<Object?> ||
        rawItems.isEmpty ||
        rawSkipped is! List<Object?> ||
        remaining is! int) {
      return null;
    }
    final List<SplitItem> items = <SplitItem>[];
    for (final Object? raw in rawItems) {
      final SplitItem? item = SplitItem.tryParse(raw);
      if (item == null) {
        return null;
      }
      items.add(item);
    }
    final List<String> skipped = <String>[];
    for (final Object? raw in rawSkipped) {
      final Object? date = raw is JsonMap ? raw['date'] : null;
      if (date is! String) {
        return null;
      }
      skipped.add(date);
    }
    return SplitResult(
      method: method,
      aiText: aiText,
      items: items,
      skippedDates: skipped,
      remainingToday: remaining,
      preferredPeriod: StudyPeriod.fromKey(data['preferred_period']),
      estimateShortfallMinutes: shortfall is int && shortfall > 0
          ? shortfall
          : null,
    );
  }

  /// Kunci metode server (`even_spread`); tidak ditampilkan (RULE-P084).
  final String method;

  /// `false`: judul adalah teks cadangan "Bagian n dari N".
  final bool aiText;
  final List<SplitItem> items;
  final List<String> skippedDates;

  /// Sisa jatah hari ini sesudah permintaan ini.
  final int remainingToday;

  /// Periode yang dipakai server; `null` bila tanpa jam.
  final StudyPeriod? preferredPeriod;

  /// Kekurangan menit bila estimasi tugas lebih besar dari total hasil
  /// pembagian (FR-P012a); `null` bila tidak ada estimasi atau sudah cukup.
  final int? estimateShortfallMinutes;
}
