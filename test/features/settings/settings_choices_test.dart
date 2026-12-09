import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';

void main() {
  group('offsetLabel', () {
    test('0 menit adalah saat tenggat', () {
      expect(SettingsChoices.offsetLabel(0), 'Saat tenggat');
    });

    test('kelipatan hari, jam, dan menit', () {
      expect(SettingsChoices.offsetLabel(1440), '1 hari sebelum');
      expect(SettingsChoices.offsetLabel(2880), '2 hari sebelum');
      expect(SettingsChoices.offsetLabel(60), '1 jam sebelum');
      expect(SettingsChoices.offsetLabel(180), '3 jam sebelum');
      expect(SettingsChoices.offsetLabel(45), '45 menit sebelum');
    });
  });

  group('serializeOffsets', () {
    test('terbesar dahulu, dipisah koma', () {
      expect(SettingsChoices.serializeOffsets(<int>{0, 1440, 60}), '1440,60,0');
    });

    test('kosong berarti tanpa pengingat', () {
      expect(SettingsChoices.serializeOffsets(<int>{}), '');
    });

    test('hasilnya dapat dibaca kembali', () {
      final String text = SettingsChoices.serializeOffsets(<int>{60, 0});
      expect(SettingsChoices.currentOffsets(text), <int>[60, 0]);
    });
  });

  group('offsetOptions', () {
    test('bawaan saja bila pengaturan memakai bawaan', () {
      expect(SettingsChoices.offsetOptions('1440,60,0'), <int>[1440, 60, 0]);
    });

    test('selisih lain dari pengaturan ikut tampil dan tidak hilang', () {
      expect(SettingsChoices.offsetOptions('120,0'), <int>[1440, 120, 60, 0]);
    });

    test('isi rusak memakai bawaan', () {
      expect(SettingsChoices.offsetOptions('abc'), <int>[1440, 60, 0]);
    });

    test('isi kosong tetap menawarkan pilihan bawaan', () {
      expect(SettingsChoices.offsetOptions(''), <int>[1440, 60, 0]);
    });
  });

  group('offsetsSummary', () {
    test('bawaan', () {
      expect(
        SettingsChoices.offsetsSummary('1440,60,0'),
        '1 hari sebelum, 1 jam sebelum, Saat tenggat',
      );
    });

    test('kosong', () {
      expect(SettingsChoices.offsetsSummary(''), 'Tidak ada pengingat');
    });
  });

  test('jam awal hari 0 sampai 6', () {
    expect(SettingsChoices.dayStartHours, <int>[0, 1, 2, 3, 4, 5, 6]);
  });
}
