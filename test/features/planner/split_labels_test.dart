import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';

void main() {
  test('lama tunggu: detik, menit, jam', () {
    expect(SplitLabels.wait(Duration.zero), '1 detik');
    expect(SplitLabels.wait(const Duration(seconds: 30)), '30 detik');
    expect(SplitLabels.wait(const Duration(seconds: 59)), '59 detik');
    expect(SplitLabels.wait(const Duration(seconds: 60)), '1 menit');
    expect(SplitLabels.wait(const Duration(seconds: 61)), '2 menit');
    expect(SplitLabels.wait(const Duration(minutes: 59)), '59 menit');
    expect(SplitLabels.wait(const Duration(hours: 1)), '1 jam');
    expect(SplitLabels.wait(const Duration(hours: 5, minutes: 20)), '5 jam');
    expect(SplitLabels.wait(const Duration(hours: 5, minutes: 40)), '6 jam');
  });

  test('perkiraan: menit, jam bulat, jam berkoma', () {
    expect(SplitLabels.approx(45), '45 mnt');
    expect(SplitLabels.approx(60), '1 jam');
    expect(SplitLabels.approx(90), '1,5 jam');
    expect(SplitLabels.approx(120), '2 jam');
    expect(SplitLabels.approx(150), '2,5 jam');
    expect(SplitLabels.approx(100), '1,7 jam');
    // 61 menit dibulatkan ke 1,0 jam: tanpa \",0\".
    expect(SplitLabels.approx(61), '1 jam');
    expect(SplitLabels.approxPrefixed(120), '± 2 jam');
    expect(SplitLabels.approxPrefixed(90), '± 1,5 jam');
  });
}
