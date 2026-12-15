import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';

/// Tab di Kotak Notifikasi (mockup 27): Semua, Tugas, Istirahat. Hanya
/// tampilan; tidak disimpan dan tidak mengubah data.
enum InboxFilter {
  all,
  tasks,
  rest;

  /// Apakah [item] tampil di tab ini. Pengingat tenggat masuk Tugas;
  /// pengingat tidur dan pesan tengah tidur masuk Istirahat. Saluran lain
  /// atau yang tak dikenal hanya tampil di Semua.
  bool matches(InboxItem item) {
    switch (this) {
      case InboxFilter.all:
        return true;
      case InboxFilter.tasks:
        return item.channel == ReminderChannel.deadline;
      case InboxFilter.rest:
        return item.isSleep;
    }
  }

  /// Item yang lolos tab ini, urutan tetap.
  List<InboxItem> apply(List<InboxItem> items) {
    return <InboxItem>[
      for (final InboxItem item in items)
        if (matches(item)) item,
    ];
  }
}
