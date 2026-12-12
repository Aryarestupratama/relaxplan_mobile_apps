import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_active_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late SharedFocusActiveStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
    store = SharedFocusActiveStore(prefs);
  });

  test('kosong pada awalnya', () {
    expect(store.read(), isNull);
  });

  test('menulis lalu membaca sesi', () async {
    final ActiveFocus session = ActiveFocus(
      startedAt: DateTime.utc(2026, 12, 12, 10),
      plannedSeconds: 1500,
      taskId: 'task-1',
    );
    await store.write(session);
    final ActiveFocus? back = store.read();
    expect(back, isNotNull);
    expect(back!.startedAt, session.startedAt);
    expect(back.plannedSeconds, 1500);
    expect(back.taskId, 'task-1');
  });

  test('clear membuang sesi', () async {
    await store.write(
      ActiveFocus(startedAt: DateTime.utc(2026, 12, 12), plannedSeconds: 60),
    );
    await store.clear();
    expect(store.read(), isNull);
    expect(prefs.containsKey(AppConstants.prefFocusActive), isFalse);
  });

  test('nilai rusak dibaca sebagai tidak ada sesi', () async {
    await prefs.setString(AppConstants.prefFocusActive, '{rusak');
    expect(store.read(), isNull);
  });
}
