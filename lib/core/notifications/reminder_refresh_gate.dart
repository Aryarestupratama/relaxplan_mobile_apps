import 'package:flutter/services.dart';

/// Menentukan apakah putaran pertama proses perlu menjadwalkan ulang SEMUA
/// pengingat (TASK-P162, TL-P24).
abstract interface class ReminderRefreshGate {
  Future<bool> isDue();

  /// Dipanggil setelah penjadwalan ulang penuh berhasil.
  Future<void> markRefreshed();
}

/// Android: `MainActivity` menyimpan satu alarm penanda. Hentikan paksa,
/// hidup ulang, dan pembaruan aplikasi membuang penanda bersama alarm lain.
/// Jatuh tempo juga setelah 24 jam. Bila ragu, anggap perlu.
class ChannelReminderRefreshGate implements ReminderRefreshGate {
  const ChannelReminderRefreshGate();

  static const MethodChannel _channel = MethodChannel(
    'relaxplan/reminder_refresh',
  );

  @override
  Future<bool> isDue() async {
    try {
      return await _channel.invokeMethod<bool>('isDue') ?? true;
    } on Object {
      return true;
    }
  }

  @override
  Future<void> markRefreshed() async {
    try {
      await _channel.invokeMethod<void>('mark');
    } on Object {
      // Tanpa penanda, pembukaan berikutnya menjadwalkan ulang semua.
    }
  }
}
