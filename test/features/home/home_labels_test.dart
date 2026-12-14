import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/features/home/ui/home_labels.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  test('keterangan tanggal memakai hari dan bulan bahasa Indonesia', () {
    // 6 Desember 2026 jatuh pada hari Minggu.
    expect(HomeLabels.dateCaption('2026-12-06'), 'Minggu, 6 Desember');
  });

  test('tanggal tidak valid dikembalikan apa adanya', () {
    expect(HomeLabels.dateCaption('bukan-tanggal'), 'bukan-tanggal');
  });

  test('hari tanpa tugas: kalimat tenang (mockup 7)', () {
    expect(
      HomeLabels.affirmation(done: 0, total: 0),
      'Hari yang tenang. Mulai dari satu langkah kecil.',
    );
  });

  test('kalimat progres hangat dan tanpa penghakiman', () {
    expect(
      HomeLabels.affirmation(done: 0, total: 3),
      'Mulai dari satu langkah kecil.',
    );
    expect(
      HomeLabels.affirmation(done: 1, total: 3),
      'Kamu sudah melangkah jauh hari ini.',
    );
    expect(
      HomeLabels.affirmation(done: 3, total: 3),
      'Semua selesai. Kamu sudah melakukan yang terbaik hari ini.',
    );
  });

  test('teks kosong per tab status', () {
    expect(
      HomeLabels.tabEmpty(TaskStatus.todo),
      'Tidak ada tugas yang menunggu.',
    );
    expect(
      HomeLabels.tabEmpty(TaskStatus.doing),
      'Belum ada yang sedang dikerjakan hari ini.',
    );
    expect(
      HomeLabels.tabEmpty(TaskStatus.done),
      'Belum ada yang selesai hari ini.',
    );
  });
}
