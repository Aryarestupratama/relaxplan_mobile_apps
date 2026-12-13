import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/floating_time.dart';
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

  /// Waktu di kanan baris: jam bila hari ini, "Kemarin", atau tanggal
  /// pendek (mis. "6 Des").
  static String timeLabel(DateTime at, DateTime now) {
    final int days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
    if (days <= 0) {
      return clock(at);
    }
    if (days == 1) {
      return AppTexts.inboxYesterday;
    }
    return DateFormat('d MMM', _locale).format(at);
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
        return RbIcons.calendar;
      case ReminderChannel.sleep:
      case ReminderChannel.sleepAffirmation:
        return RbIcons.sleep;
      case ReminderChannel.focus:
      case null:
        return RbIcons.bell;
    }
  }
}
