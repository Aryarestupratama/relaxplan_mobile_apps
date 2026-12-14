import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Satu hari pada usulan pembagian.
class SplitItem {
  const SplitItem({
    required this.date,
    required this.portionPercent,
    required this.minutes,
    required this.title,
    required this.description,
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
    if (date is! String ||
        FloatingTime.parseDate(date) == null ||
        portion is! int ||
        minutes is! int ||
        title is! String ||
        title.trim().isEmpty) {
      return null;
    }
    return SplitItem(
      date: date,
      portionPercent: portion,
      minutes: minutes,
      title: title,
      description: description is String ? description : '',
    );
  }

  /// `YYYY-MM-DD`. Dipakai apa adanya: server dapat memotong tanggal mulai.
  final String date;
  final int portionPercent;
  final int minutes;
  final String title;
  final String description;

  /// Salinan untuk pratinjau yang dapat diedit (FR-P014). Pengguna hanya
  /// mengubah tanggal dan porsi; menit ikut porsi lewat `SplitPreview`.
  SplitItem copyWith({String? date, int? portionPercent, int? minutes}) {
    return SplitItem(
      date: date ?? this.date,
      portionPercent: portionPercent ?? this.portionPercent,
      minutes: minutes ?? this.minutes,
      title: title,
      description: description,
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
  });

  /// `null` bila bentuknya tidak sesuai kontrak.
  static SplitResult? tryParse(JsonMap data) {
    final Object? method = data['method'];
    final Object? aiText = data['ai_text'];
    final Object? rawItems = data['items'];
    final Object? rawSkipped = data['skipped'];
    final Object? remaining = data['remaining_today'];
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
}
