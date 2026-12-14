import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_form_validation.dart';

// 6 Desember 2026 adalah hari Minggu.
const String _today = '2026-12-06';

const SplitDraft _valid = SplitDraft(
  title: 'Laporan praktikum',
  startDate: _today,
  deadline: '2026-12-10',
  minutes: 60,
);

SplitFormErrors _validate(SplitDraft draft) => SplitFormValidator.validate(
  draft,
  today: _today,
  limits: SplitLimits.fallback,
);

void main() {
  test('isian lengkap lolos', () {
    expect(_validate(_valid).hasAny, isFalse);
  });

  test('nama dan tenggat wajib, menit 1 sampai 1440', () {
    final SplitFormErrors errors = _validate(
      const SplitDraft(startDate: _today),
    );
    expect(errors.title, AppTexts.errorTitleRequired);
    expect(errors.deadline, AppTexts.splitErrorDeadlineRequired);
    // Menit punya bawaan (stepper), jadi isian kosong tidak galat di sini.
    expect(errors.minutes, isNull);

    for (final int bad in <int>[0, 1441, -15]) {
      expect(
        _validate(_valid.copyWith(minutes: bad)).minutes,
        AppTexts.splitErrorMinutes,
        reason: '$bad',
      );
    }
    for (final int good in <int>[1, 15, 720, 1440]) {
      expect(_validate(_valid.copyWith(minutes: good)).minutes, isNull);
    }
  });

  test('panjang nama dan catatan dibatasi', () {
    expect(
      _validate(_valid.copyWith(title: 'a' * 121)).title,
      AppTexts.errorTitleTooLong(120),
    );
    expect(_validate(_valid.copyWith(note: 'a' * 500)).note, isNull);
    expect(
      _validate(_valid.copyWith(note: 'a' * 501)).note,
      AppTexts.splitErrorNoteTooLong(500),
    );
  });

  test('tenggat tidak di masa lalu dan tidak sebelum mulai', () {
    expect(
      _validate(_valid.copyWith(deadline: '2026-12-05')).deadline,
      AppTexts.splitErrorDeadlinePast,
    );
    expect(
      _validate(
        _valid.copyWith(startDate: '2026-12-09', deadline: '2026-12-08'),
      ).deadline,
      AppTexts.splitErrorDeadlineBeforeStart,
    );
    expect(_validate(_valid.copyWith(deadline: _today)).hasAny, isFalse);
  });

  test('rentang maksimal 31 hari, dihitung sejak hari ini', () {
    // 6 Des s.d. 5 Jan = 31 hari.
    expect(_validate(_valid.copyWith(deadline: '2027-01-05')).deadline, isNull);
    expect(
      _validate(_valid.copyWith(deadline: '2027-01-06')).deadline,
      AppTexts.splitErrorRangeTooLong(31),
    );
    // Mulai yang sudah lewat dipotong ke hari ini, seperti di server.
    expect(
      _validate(
        _valid.copyWith(startDate: '2026-11-01', deadline: '2026-12-10'),
      ).deadline,
      isNull,
    );
  });

  test('semua hari dalam rentang dilewati ditolak', () {
    // Rentang hanya Minggu (6) dan Senin (7 Des).
    final SplitDraft twoDays = _valid.copyWith(deadline: '2026-12-07');
    expect(
      _validate(twoDays.copyWith(skipWeekdays: <int>{7, 1})).skipWeekdays,
      AppTexts.splitErrorAllSkipped,
    );
    expect(
      _validate(twoDays.copyWith(skipWeekdays: <int>{7})).skipWeekdays,
      isNull,
    );
  });

  test('permintaan hanya memuat tujuh isian formulir (FR-P018)', () {
    final SplitRequest? request = SplitFormValidator.toRequest(
      _valid.copyWith(
        title: '  Laporan  ',
        skipWeekdays: <int>{7, 3},
        note: '   ',
      ),
    );

    expect(request?.toJson(), <String, Object?>{
      'title': 'Laporan',
      'category_id': null,
      'start_date': _today,
      'deadline': '2026-12-10',
      'minutes_per_day': 60,
      'skip_weekdays': <int>[3, 7],
      'note': null,
    });
  });

  test('galat server dipetakan ke kolomnya', () {
    final SplitFormErrors errors = SplitFormErrors.fromServer(
      const <String, List<String>>{
        'category_id': <String>['Kategori tidak ditemukan.'],
        'skip_weekdays.0': <String>['Hari tidak valid.'],
      },
    );
    expect(errors.category, 'Kategori tidak ditemukan.');
    expect(errors.skipWeekdays, 'Hari tidak valid.');
    expect(errors.title, isNull);
  });
}
