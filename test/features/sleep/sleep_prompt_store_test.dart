import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/sleep/data/sleep_prompt_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SharedSleepPromptStore> makeStore([
    Map<String, Object> initial = const <String, Object>{},
  ]) async {
    SharedPreferences.setMockInitialValues(initial);
    return SharedSleepPromptStore(await SharedPreferences.getInstance());
  }

  test('tugas yang belum ditandai belum pernah ditanya', () async {
    final SharedSleepPromptStore store = await makeStore();
    expect(store.wasPrompted('t1'), isFalse);
  });

  test('markPrompted mengingat ID tugas', () async {
    final SharedSleepPromptStore store = await makeStore();
    await store.markPrompted('t1');
    expect(store.wasPrompted('t1'), isTrue);
    expect(store.wasPrompted('t2'), isFalse);
  });

  test('menandai dua kali tidak menggandakan ID', () async {
    final SharedPreferences prefs = await (() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      return SharedPreferences.getInstance();
    })();
    final SharedSleepPromptStore store = SharedSleepPromptStore(prefs);
    await store.markPrompted('t1');
    await store.markPrompted('t1');
    expect(prefs.getStringList(AppConstants.prefSleepPrompted), <String>['t1']);
  });

  test('daftar dibatasi; ID paling lama dibuang lebih dulu', () async {
    final SharedSleepPromptStore store = await makeStore(<String, Object>{
      AppConstants.prefSleepPrompted: <String>[
        for (int i = 0; i < AppConstants.sleepPromptedMax; i++) 'old-$i',
      ],
    });
    await store.markPrompted('baru');
    expect(store.wasPrompted('baru'), isTrue);
    expect(store.wasPrompted('old-0'), isFalse);
    expect(
      store.wasPrompted('old-${AppConstants.sleepPromptedMax - 1}'),
      isTrue,
    );
  });

  test('clear membuang semua penanda', () async {
    final SharedSleepPromptStore store = await makeStore();
    await store.markPrompted('t1');
    await store.clear();
    expect(store.wasPrompted('t1'), isFalse);
  });
}
