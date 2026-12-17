import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/settings/ui/profile_card.dart';

void main() {
  test('huruf awal dari kata pertama nama', () {
    expect(ProfileCard.initialsOf('Dinda Pratiwi'), 'D');
    expect(ProfileCard.initialsOf('  dewi  '), 'D');
    expect(ProfileCard.initialsOf('Aryaresta Restu Pratama'), 'A');
    expect(ProfileCard.initialsOf('   '), '');
  });
}
