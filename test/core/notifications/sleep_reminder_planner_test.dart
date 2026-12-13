import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/notifications/sleep_reminder_planner.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

String _at(DateTime d) => d.toIso8601String().substring(0, 16);

SleepPlan _plan({
  String bedtime = '21:00',
  int target = 480,
  bool bed = true,
  bool mid = true,
}) {
  return SleepPlan(
    bedtime: bedtime,
    targetMinutes: target,
    bedtimeEnabled: bed,
    affirmationEnabled: mid,
  );
}

List<PlannedReminder> _build(
  SleepPlan plan, {
  DateTime? now,
  int windowDays = 14,
}) {
  return SleepReminderPlanner.build(
    plan: plan,
    now: now ?? DateTime(2026, 12, 9, 10),
    windowDays: windowDays,
  );
}

void main() {
  group('SleepReminderPlanner', () {
    test('bawaan: dua pengingat per hari selama 14 hari, urut waktu', () {
      final List<PlannedReminder> list = _build(_plan());

      expect(list, hasLength(28));
      expect(list.first.key, 'sleep:bedtime:2026-12-09');
      expect(_at(list.first.fireAt), '2026-12-09T21:00');
      expect(list[1].key, 'sleep:mid:2026-12-09');
      expect(_at(list[1].fireAt), '2026-12-10T01:00');
      for (int i = 1; i < list.length; i++) {
        expect(list[i].fireAt.isBefore(list[i - 1].fireAt), isFalse);
      }
      // Hari terakhir: jam tidur 22 Desember; titik tengah 23 Desember 01.00
      // masih di dalam jendela, jam tidur 23 Desember tidak.
      expect(_at(list.last.fireAt), '2026-12-23T01:00');
    });

    test('saluran, teks, dan payload; tidak terkait tugas', () {
      final List<PlannedReminder> list = _build(_plan());
      final PlannedReminder bed = list[0];
      final PlannedReminder mid = list[1];

      expect(bed.channel, ReminderChannel.sleep);
      expect(bed.title, AppTexts.sleepReminderTitle);
      expect(bed.body, 'Yuk istirahat, biar kualitas tidur terjaga.');
      expect(mid.channel, ReminderChannel.sleepAffirmation);
      expect(
        mid.body,
        'Kamu sudah melakukan yang terbaik hari ini. Kamu berharga.',
      );
      for (final PlannedReminder r in list) {
        expect(r.taskId, isNull);
        expect(r.payload, ReminderPayload.sleep);
        expect(r.payload, 'sleep');
      }
    });

    test('dua pengingat dapat dimatikan terpisah (FR-P025)', () {
      final List<PlannedReminder> onlyBed = _build(_plan(mid: false));
      final List<PlannedReminder> onlyMid = _build(_plan(bed: false));

      expect(onlyBed, hasLength(14));
      expect(onlyBed.every((r) => r.channel == ReminderChannel.sleep), isTrue);
      expect(onlyMid, hasLength(14));
      expect(
        onlyMid.every((r) => r.channel == ReminderChannel.sleepAffirmation),
        isTrue,
      );
      expect(_build(_plan(bed: false, mid: false)), isEmpty);
    });

    test('jam tidur yang rusak tidak menghasilkan apa pun', () {
      expect(_build(_plan(bedtime: '25:99')), isEmpty);
      expect(_build(_plan(bedtime: '')), isEmpty);
    });

    test(
      'titik tengah lewat tengah malam: jam tidur kemarin ikut dihitung',
      () {
        // Sekarang 02.00; jam tidur 23.00 kemarin berarti pesan pukul 03.00.
        final List<PlannedReminder> list = _build(
          _plan(bedtime: '23:00', bed: false),
          now: DateTime(2026, 12, 10, 2),
          windowDays: 1,
        );

        expect(list.first.key, 'sleep:mid:2026-12-09');
        expect(_at(list.first.fireAt), '2026-12-10T03:00');
      },
    );

    test('target ganjil: setengahnya dibulatkan ke bawah per menit', () {
      final List<PlannedReminder> list = _build(_plan(target: 450, bed: false));

      expect(_at(list.first.fireAt), '2026-12-10T00:45');
    });

    test('yang sudah lewat atau tepat sekarang tidak dibuat', () {
      final List<PlannedReminder> list = _build(
        _plan(mid: false),
        now: DateTime(2026, 12, 9, 21),
      );

      expect(list.first.key, 'sleep:bedtime:2026-12-10');
    });

    test('batas jendela: jam tidur di luar jendela tidak masuk', () {
      // Jendela 1 hari dari 9 Des 10.00: sampai 10 Des 10.00.
      final List<PlannedReminder> list = _build(_plan(), windowDays: 1);

      expect(list.map((r) => r.key).toList(), <String>[
        'sleep:bedtime:2026-12-09',
        'sleep:mid:2026-12-09',
      ]);
    });

    test('kunci unik dan stabil antarpanggilan', () {
      final List<PlannedReminder> a = _build(_plan());
      final List<PlannedReminder> b = _build(_plan());

      expect(a.map((r) => r.key).toSet(), hasLength(a.length));
      expect(a.map((r) => r.key).toList(), b.map((r) => r.key).toList());
    });
  });
}
