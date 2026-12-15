import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';

/// Notifikasi satu "hari" tampilan, untuk judul bagian "Hari ini",
/// "Kemarin", atau tanggal (mockup 27). "Hari" mengikuti jam awal hari
/// ([DayClock], RULE-P033), jadi pesan pukul 01.00 masih bagian hari
/// sebelumnya.
class InboxGroup {
  const InboxGroup({
    required this.daysAgo,
    required this.date,
    required this.items,
  });

  /// Selisih hari tampilan dari hari ini: 0 hari ini, 1 kemarin, dan
  /// seterusnya (tidak pernah negatif).
  final int daysAgo;

  /// Tanggal hari tampilan itu.
  final DateTime date;

  final List<InboxItem> items;

  /// Mengelompokkan [items] (sudah terurut terbaru dulu) per hari tampilan
  /// pada [now]; urutan kelompok dan isinya tidak berubah.
  static List<InboxGroup> build(
    List<InboxItem> items,
    DateTime now,
    DayClock clock,
  ) {
    final String today = clock.displayDate(now);
    final List<InboxGroup> groups = <InboxGroup>[];
    String? currentKey;
    List<InboxItem> bucket = <InboxItem>[];

    void flush() {
      final String? key = currentKey;
      if (key == null) {
        return;
      }
      final int days = FloatingTime.daysBetween(key, today) ?? 0;
      groups.add(
        InboxGroup(
          daysAgo: days < 0 ? 0 : days,
          date: FloatingTime.parseDate(key) ?? now,
          items: bucket,
        ),
      );
    }

    for (final InboxItem item in items) {
      final String key = clock.displayDate(item.effectiveAt(now));
      if (key != currentKey) {
        flush();
        currentKey = key;
        bucket = <InboxItem>[];
      }
      bucket.add(item);
    }
    flush();
    return groups;
  }
}
