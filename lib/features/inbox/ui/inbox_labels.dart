import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/inbox/data/inbox_group.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';

/// Teks dan ikon tampilan Kotak Notifikasi. Fungsi murni; butuh data
/// tanggal bahasa Indonesia yang sudah diinisialisasi
/// (`initializeDateFormatting('id')` di `bootstrap`).
abstract final class InboxLabels {
  static const String _locale = 'id';

  /// Jam `09.00` dari [at].
  static String clock(DateTime at) {
    return AppTexts.clockText(FloatingTime.formatTime(at.hour, at.minute));
  }

  /// Waktu di bawah isi baris (mockup 27): relatif untuk hari ini
  /// ("Baru saja", "12 menit lalu", "2 jam lalu"), "Kemarin 21.00" untuk
  /// kemarin, dan tanggal pendek dengan jam (mis. "6 Des, 09.00") untuk yang
  /// lebih lama. Hari mengikuti jam awal hari ([clock]).
  static String timeLabel(DateTime at, DateTime now, DayClock clock) {
    final int days =
        FloatingTime.daysBetween(
          clock.displayDate(at),
          clock.displayDate(now),
        ) ??
        0;
    if (days <= 0) {
      final int minutes = now.difference(at).inMinutes;
      if (minutes < 1) {
        return AppTexts.inboxJustNow;
      }
      if (minutes < 60) {
        return AppTexts.inboxMinutesAgo(minutes);
      }
      return AppTexts.inboxHoursAgo(minutes ~/ 60);
    }
    if (days == 1) {
      return AppTexts.inboxYesterdayAt(InboxLabels.clock(at));
    }
    final String date = DateFormat('d MMM', _locale).format(at);
    return '$date, ${InboxLabels.clock(at)}';
  }

  /// Judul bagian: "Hari ini", "Kemarin", atau tanggal penuh pendek
  /// (mis. "6 Desember").
  static String groupTitle(InboxGroup group) {
    if (group.daysAgo <= 0) {
      return AppTexts.inboxGroupToday;
    }
    if (group.daysAgo == 1) {
      return AppTexts.inboxYesterday;
    }
    return DateFormat('d MMMM', _locale).format(group.date);
  }

  /// "Ditunda sampai 15.30" untuk hari ini, atau dengan tanggal pendek bila
  /// bukan hari ini (mis. "Ditunda sampai 7 Des, 09.00").
  static String snoozedUntil(DateTime until, DateTime now) {
    final bool sameDay =
        until.year == now.year &&
        until.month == now.month &&
        until.day == now.day;
    final String time = sameDay
        ? clock(until)
        : '${DateFormat('d MMM', _locale).format(until)}, ${clock(until)}';
    return AppTexts.inboxSnoozedUntil(time);
  }

  /// Kabar singkat setelah menunda: "Oke, kami ingatkan lagi pukul 15.30."
  static String snoozedDone(DateTime until, DateTime now) {
    final bool sameDay =
        until.year == now.year &&
        until.month == now.month &&
        until.day == now.day;
    final String time = sameDay
        ? clock(until)
        : '${DateFormat('d MMM', _locale).format(until)}, ${clock(until)}';
    return AppTexts.inboxSnoozedDone(time);
  }

  /// Label pilihan Tunda.
  static String snoozeOption(SnoozeOption option) {
    switch (option) {
      case SnoozeOption.shortWhile:
        return AppTexts.inboxSnoozeIn(AppConstants.inboxSnoozeShortMinutes);
      case SnoozeOption.longWhile:
        return AppTexts.inboxSnoozeIn(AppConstants.inboxSnoozeLongMinutes);
      case SnoozeOption.tomorrowMorning:
        return AppTexts.inboxSnoozeTomorrow;
    }
  }

  /// Ikon kotak per saluran; saluran tak dikenal memakai lonceng.
  static IconData icon(String kind) {
    switch (ReminderChannel.fromId(kind)) {
      case ReminderChannel.deadline:
        return RbIcons.flag;
      case ReminderChannel.sleep:
      case ReminderChannel.sleepAffirmation:
        return RbIcons.sleep;
      case ReminderChannel.focus:
        return RbIcons.focus;
      case null:
        return RbIcons.bell;
    }
  }
}
