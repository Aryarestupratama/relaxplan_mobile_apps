import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/crisis/state/crisis_providers.dart';

class _Session extends SessionController {
  _Session(this._initial);

  final SessionState _initial;

  @override
  SessionState build() => _initial;

  void change(SessionState next) => state = next;
}

const SignedIn _signedIn = SignedIn(
  SessionProfile(
    name: 'Dewi',
    email: 'dewi@example.test',
    emailVerified: false,
  ),
);

void main() {
  test('mengambil sekali setiap kali sesi menjadi masuk', () async {
    int calls = 0;
    final _Session session = _Session(const SignedOut());
    final ProviderContainer container = ProviderContainer.test(
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        crisisContactsRefreshProvider.overrideWithValue(() async => calls++),
      ],
    );
    container.listen(crisisContactsPrefetchProvider, (previous, next) {});
    expect(calls, 0);

    session.change(_signedIn);
    await container.pump();
    expect(calls, 1);

    // Perubahan lain selama tetap masuk tidak mengambil ulang.
    session.change(
      const SignedIn(
        SessionProfile(
          name: 'Dewi',
          email: 'dewi@example.test',
          emailVerified: true,
        ),
      ),
    );
    await container.pump();
    expect(calls, 1);
  });
}
