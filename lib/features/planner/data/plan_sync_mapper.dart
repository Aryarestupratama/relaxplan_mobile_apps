import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `plan` (Schema 5; aturan server di
/// `RelaxplanEntity::Plan`). Hanya di sini JSON rencana dibuat.
JsonMap planSyncData(Plan plan) {
  return <String, Object?>{
    'title': plan.title,
    'category_id': plan.categoryId,
    'start_date': plan.startDate,
    'end_date': plan.endDate,
    'minutes_per_day': plan.minutesPerDay,
    'skip_weekdays': plan.skipWeekdays,
    'method_key': plan.methodKey,
    'ai_text': plan.aiText,
    'client_updated_at': plan.updatedAt,
  };
}
