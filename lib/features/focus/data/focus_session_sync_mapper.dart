import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `focus_session` (Schema ENT-P07). Hanya di sini JSON
/// sesi fokus dibuat.
JsonMap focusSessionSyncData(FocusSession session) {
  return <String, Object?>{
    'task_id': session.taskId,
    'kind': session.kind,
    'planned_seconds': session.plannedSeconds,
    'actual_seconds': session.actualSeconds,
    'started_at': session.startedAt,
    'ended_at': session.endedAt,
    'completed': session.completed,
    'client_updated_at': session.updatedAt,
  };
}
