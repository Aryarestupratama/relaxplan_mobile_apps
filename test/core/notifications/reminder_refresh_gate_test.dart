import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_refresh_gate.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';

class _Gate implements ReminderRefreshGate {
  bool due = true;
  int marks = 0;
  @override
  Future<bool> isDue() async => due;
  @override
  Future<void> markRefreshed() async => marks++;
}

class _Platform implements ReminderPlatform {
  int scheduled = 0;
  bool fail = false;
  @override
  Future<void> initialize() async {}
  @override
  Future<ReminderCapabilities> capabilities() async =>
      const ReminderCapabilities(
        exactAlarmsAllowed: true,
        timezoneId: 'Asia/Jakarta',
      );
  @override
  Future<bool> schedule(ReminderRequest request) async {
    if (fail) {
      throw Exception('gagal');
    }
    scheduled++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Store implements ReminderStore {
  final Map<String, StoredReminder> rows = <String, StoredReminder>{};
  @override
  Future<Map<String, StoredReminder>> readAll() async => Map.of(rows);
  @override
  Future<void> apply({
    required List<StoredReminder> upserts,
    required List<String> deleteKeys,
  }) async {
    deleteKeys.forEach(rows.remove);
    for (final StoredReminder row in upserts) {
      rows[row.key] = row;
    }
  }

  @override
  Future<void> clear() async => rows.clear();
}

void main() {
  final _Store store = _Store();
  final _Gate gate = _Gate();

  Future<_Platform> open({bool fail = false}) async {
    final _Platform platform = _Platform()..fail = fail;
    await ReminderScheduler(
      platform: platform,
      store: store,
      refreshGate: gate,
      clock: () => DateTime(2026, 12, 23, 8),
      loadInput: () async => const ReminderPlanInput(
        tasks: <ReminderTask>[
          ReminderTask(id: 'a', title: 'A', dueDate: '2026-12-25'),
        ],
        reminderOffsets: '0',
        hideTitleOnLockscreen: false,
      ),
    ).replan();
    return platform;
  }

  test('jadwal ulang penuh hanya saat jatuh tempo', () async {
    expect((await open()).scheduled, 1);
    expect(gate.marks, 1);

    gate.due = false;
    expect((await open()).scheduled, 0);
    expect(gate.marks, 1);

    gate.due = true;
    expect((await open(fail: true)).scheduled, 0);
    expect(gate.marks, 1);
  });
}
