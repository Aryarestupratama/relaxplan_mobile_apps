import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `sleep_log` (Schema ENT-P12). Hanya di sini JSON
/// catatan tidur dibuat.
JsonMap sleepLogSyncData(SleepLog log) {
  return <String, Object?>{
    'sleep_date': log.sleepDate,
    'bedtime': log.bedtime,
    'wake_time': log.wakeTime,
    'client_updated_at': log.updatedAt,
  };
}
