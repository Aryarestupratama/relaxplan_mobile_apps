import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/storage/token_storage.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/auth/data/auth_repository.dart';
import 'package:relaxplan/features/auth/data/auth_session_result.dart';
import 'package:relaxplan/features/auth/data/profile_storage.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/auth_providers.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_outcome.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';

class _MemoryTokens implements TokenStorage {
  _MemoryTokens([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class _MemoryProfiles implements ProfileStorage {
  _MemoryProfiles([this.profile]);

  SessionProfile? profile;

  @override
  Future<SessionProfile?> read() async => profile;

  @override
  Future<void> write(SessionProfile value) async => profile = value;

  @override
  Future<void> clear() async => profile = null;
}

const SessionProfile _unverified = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: false,
);
const SessionProfile _verified = SessionProfile(
  name: 'Dewi',
  email: 'dewi@example.test',
  emailVerified: true,
);

class _FakeRepository implements AuthRepository {
  AuthSessionResult? session;
  ApiException? loginError;
  SessionProfile? profile;
  ApiException? profileError;
  ResendResult resend = const ResendResult(
    emailVerified: false,
    emailSent: true,
  );
  ApiException? logoutError;
  int logoutCalls = 0;
  ApiException? deleteError;
  final List<String> deletedWith = <String>[];
  void Function()? onDelete;
  void Function()? onLogout;

  @override
  Future<AuthSessionResult> login({
    required String email,
    required String password,
  }) async {
    final ApiException? error = loginError;
    if (error != null) {
      throw error;
    }
    return session ?? const AuthSessionResult(token: 'tok', profile: _verified);
  }

  @override
  Future<AuthSessionResult> register({
    required String name,
    required String email,
    required String password,
  }) => login(email: email, password: password);

  @override
  Future<void> forgotPassword({required String email}) async {}

  @override
  Future<ResendResult> resendVerification() async => resend;

  @override
  Future<SessionProfile> fetchProfile() async {
    final ApiException? error = profileError;
    if (error != null) {
      throw error;
    }
    return profile ?? _verified;
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    deletedWith.add(password);
    onDelete?.call();
    final ApiException? error = deleteError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    onLogout?.call();
    final ApiException? error = logoutError;
    if (error != null) {
      throw error;
    }
  }
}

class _Setup {
  _Setup({String? token, SessionProfile? profile})
    : tokens = _MemoryTokens(token),
      profiles = _MemoryProfiles(profile) {
    container = ProviderContainer(
      overrides: [
        tokenStorageProvider.overrideWithValue(tokens),
        profileStorageProvider.overrideWithValue(profiles),
        authRepositoryProvider.overrideWithValue(repository),
        localDataWiperProvider.overrideWithValue(() async {
          if (wipeFails) {
            throw Exception('gagal');
          }
          wipeCalls++;
        }),
        reminderCancellerProvider.overrideWithValue(() async {
          if (cancelRemindersFails) {
            throw Exception('gagal');
          }
          cancelReminderCalls++;
        }),
      ],
    );
    addTearDown(container.dispose);
  }

  final _MemoryTokens tokens;
  final _MemoryProfiles profiles;
  final _FakeRepository repository = _FakeRepository();
  late final ProviderContainer container;
  int wipeCalls = 0;
  int cancelReminderCalls = 0;
  bool wipeFails = false;
  bool cancelRemindersFails = false;

  SessionController get controller =>
      container.read(sessionControllerProvider.notifier);

  SessionState get state => container.read(sessionControllerProvider);

  /// Membaca penyimpanan lalu menunggu pemulihan sesi selesai.
  Future<void> start() async {
    container.read(sessionControllerProvider);
    await pumpEventQueue();
  }
}

void main() {
  group('pemulihan sesi', () {
    test('tanpa token: belum masuk', () async {
      final _Setup s = _Setup();
      expect(
        s.container.read(sessionControllerProvider),
        isA<SessionLoading>(),
      );
      await s.start();
      expect(s.state, isA<SignedOut>());
    });

    test('token dan ringkasan akun: sudah masuk tanpa jaringan', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      final SessionState state = s.state;
      expect(state, isA<SignedIn>());
      expect((state as SignedIn).profile, _verified);
    });

    test('token tanpa ringkasan akun: token dibuang, belum masuk', () async {
      final _Setup s = _Setup(token: 'tok');
      await s.start();
      expect(s.state, isA<SignedOut>());
      expect(s.tokens.token, isNull);
    });
  });

  group('masuk dan daftar', () {
    test('masuk berhasil menyimpan token dan ringkasan akun', () async {
      final _Setup s = _Setup();
      await s.start();
      s.repository.session = const AuthSessionResult(
        token: 'tok-baru',
        profile: _verified,
      );

      final ApiException? error = await s.controller.signIn(
        email: ' dewi@example.test ',
        password: 'rahasia123',
      );

      expect(error, isNull);
      expect(s.tokens.token, 'tok-baru');
      expect(s.profiles.profile, _verified);
      expect(s.state, isA<SignedIn>());
    });

    test('masuk gagal mengembalikan galat dan sesi tidak berubah', () async {
      final _Setup s = _Setup();
      await s.start();
      s.repository.loginError = const ApiException(
        kind: ApiErrorKind.unauthenticated,
        message: 'x',
        code: 'invalid_credentials',
      );

      final ApiException? error = await s.controller.signIn(
        email: 'a@b.cd',
        password: 'salah',
      );

      expect(error?.code, 'invalid_credentials');
      expect(s.tokens.token, isNull);
      expect(s.state, isA<SignedOut>());
    });

    test('daftar dengan email gagal terkirim menandai mailNotSent', () async {
      final _Setup s = _Setup();
      await s.start();
      s.repository.session = const AuthSessionResult(
        token: 'tok',
        profile: _unverified,
        emailSent: false,
      );

      expect(
        await s.controller.signUp(
          name: 'Dewi',
          email: 'dewi@example.test',
          password: 'rahasia123',
        ),
        isNull,
      );

      final SignedIn state = s.state as SignedIn;
      expect(state.mailNotSent, isTrue);
      expect(state.isVerified, isFalse);
    });
  });

  group('verifikasi email', () {
    test('checkVerification: terverifikasi memperbarui sesi', () async {
      final _Setup s = _Setup(token: 'tok', profile: _unverified);
      await s.start();
      s.repository.profile = _verified;

      final VerificationOutcome outcome = await s.controller
          .checkVerification();

      expect(outcome.verified, isTrue);
      expect((s.state as SignedIn).isVerified, isTrue);
      expect(s.profiles.profile, _verified);
    });

    test(
      'checkVerification: belum terverifikasi tidak mengubah sesi',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _unverified);
        await s.start();
        s.repository.profile = _unverified;

        final VerificationOutcome outcome = await s.controller
            .checkVerification();

        expect(outcome.verified, isFalse);
        expect(outcome.error, isNull);
        expect((s.state as SignedIn).isVerified, isFalse);
      },
    );

    test(
      'akun nonaktif: keluar, data lokal dihapus, pesan server tampil',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _unverified);
        await s.start();
        s.repository.profileError = const ApiException(
          kind: ApiErrorKind.accountInactive,
          message: 'Akunmu sedang dinonaktifkan.',
          code: 'account_inactive',
        );

        final VerificationOutcome outcome = await s.controller
            .checkVerification();

        expect(outcome.error?.kind, ApiErrorKind.accountInactive);
        expect(s.wipeCalls, 1);
        expect(s.tokens.token, isNull);
        final SessionState state = s.state;
        expect(state, isA<SignedOut>());
        expect((state as SignedOut).notice, 'Akunmu sedang dinonaktifkan.');
      },
    );

    test('resend: email terkirim menghapus penanda mailNotSent', () async {
      final _Setup s = _Setup();
      await s.start();
      s.repository.session = const AuthSessionResult(
        token: 'tok',
        profile: _unverified,
        emailSent: false,
      );
      await s.controller.signIn(email: 'a@b.cd', password: 'x');
      expect((s.state as SignedIn).mailNotSent, isTrue);

      final VerificationOutcome outcome = await s.controller
          .resendVerification();

      expect(outcome.sent, isTrue);
      expect((s.state as SignedIn).mailNotSent, isFalse);
    });
  });

  group('keluar', () {
    test(
      'keluar sukarela: cabut token, hapus data, kembali ke Masuk',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _verified);
        await s.start();

        final bool done = await s.controller.signOut();

        expect(done, isTrue);
        expect(s.repository.logoutCalls, 1);
        expect(s.wipeCalls, 1);
        expect(s.cancelReminderCalls, 1);
        expect(s.tokens.token, isNull);
        expect(s.profiles.profile, isNull);
        final SessionState state = s.state;
        expect(state, isA<SignedOut>());
        expect((state as SignedOut).notice, isNull);
      },
    );

    test(
      'pengingat gagal dibatalkan: tetap keluar dan kredensial hilang',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _verified);
        s.cancelRemindersFails = true;
        await s.start();

        expect(await s.controller.signOut(), isTrue);
        expect(s.tokens.token, isNull);
        expect(s.state, isA<SignedOut>());
      },
    );

    test('data lokal gagal dihapus: pengingat tidak dibatalkan', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      s.wipeFails = true;
      await s.start();

      expect(await s.controller.signOut(), isFalse);
      expect(s.cancelReminderCalls, 0);
    });

    test('keluar saat offline tetap menghapus data lokal', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.repository.logoutError = const ApiException(
        kind: ApiErrorKind.offline,
        message: AppTexts.errorOffline,
      );

      expect(await s.controller.signOut(), isTrue);
      expect(s.wipeCalls, 1);
      expect(s.state, isA<SignedOut>());
    });

    test('data lokal gagal dihapus: sesi tetap berjalan', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.wipeFails = true;

      expect(await s.controller.signOut(), isFalse);
      expect(s.state, isA<SignedIn>());
      expect(s.tokens.token, 'tok');
    });

    test(
      '401 saat keluar sukarela tidak memunculkan pesan sesi berakhir',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _verified);
        await s.start();
        s.repository.onLogout = () =>
            s.container.read(sessionExpiredSignalProvider).notify();

        expect(await s.controller.signOut(), isTrue);
        await pumpEventQueue();
        expect((s.state as SignedOut).notice, isNull);
        expect(s.wipeCalls, 1);
      },
    );
  });

  group('hapus akun', () {
    test('berhasil: data lokal dan kredensial dihapus, pesan hangat', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();

      final ApiException? error = await s.controller.deleteAccount(
        password: 'rahasia123',
      );

      expect(error, isNull);
      expect(s.repository.deletedWith, <String>['rahasia123']);
      expect(s.repository.logoutCalls, 0);
      expect(s.wipeCalls, 1);
      expect(s.tokens.token, isNull);
      expect(s.profiles.profile, isNull);
      final SessionState state = s.state;
      expect(state, isA<SignedOut>());
      expect((state as SignedOut).notice, AppTexts.deleteAccountDone);
    });

    test('akun belum terverifikasi tetap bisa dihapus', () async {
      final _Setup s = _Setup(token: 'tok', profile: _unverified);
      await s.start();

      expect(await s.controller.deleteAccount(password: 'x'), isNull);
      expect(s.state, isA<SignedOut>());
    });

    test('sandi salah (422): galat dikembalikan, sesi dan data utuh', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.repository.deleteError = const ApiException(
        kind: ApiErrorKind.validation,
        message: AppTexts.errorValidation,
        statusCode: 422,
        fieldErrors: <String, List<String>>{
          'password': <String>['Kata sandi tidak cocok.'],
        },
      );

      final ApiException? error = await s.controller.deleteAccount(
        password: 'salah',
      );

      expect(error?.kind, ApiErrorKind.validation);
      expect(error?.fieldErrors['password'], isNotEmpty);
      expect(s.wipeCalls, 0);
      expect(s.tokens.token, 'tok');
      expect(s.state, isA<SignedIn>());
    });

    test('offline: galat dikembalikan, data lokal tidak dihapus', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.repository.deleteError = const ApiException(
        kind: ApiErrorKind.offline,
        message: AppTexts.errorOffline,
      );

      final ApiException? error = await s.controller.deleteAccount(
        password: 'rahasia123',
      );

      expect(error?.kind, ApiErrorKind.offline);
      expect(s.wipeCalls, 0);
      expect(s.state, isA<SignedIn>());
    });

    test('401: keluar dengan pesan sesi berakhir', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.repository.onDelete = () =>
          s.container.read(sessionExpiredSignalProvider).notify();
      s.repository.deleteError = const ApiException(
        kind: ApiErrorKind.unauthenticated,
        message: AppTexts.errorUnauthenticated,
        statusCode: 401,
      );

      final ApiException? error = await s.controller.deleteAccount(
        password: 'rahasia123',
      );
      await pumpEventQueue();

      expect(error?.kind, ApiErrorKind.unauthenticated);
      expect(s.wipeCalls, 1);
      final SessionState state = s.state;
      expect(state, isA<SignedOut>());
      expect((state as SignedOut).notice, AppTexts.errorUnauthenticated);
    });

    test('akun dinonaktifkan: keluar dengan pesan server', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.repository.deleteError = const ApiException(
        kind: ApiErrorKind.accountInactive,
        message: 'Akunmu sedang dinonaktifkan.',
        statusCode: 403,
      );

      await s.controller.deleteAccount(password: 'x');

      final SessionState state = s.state;
      expect(state, isA<SignedOut>());
      expect((state as SignedOut).notice, 'Akunmu sedang dinonaktifkan.');
    });

    test('sinyal 401 selama penghapusan tidak menimpa pesan sukses', () async {
      final _Setup s = _Setup(token: 'tok', profile: _verified);
      await s.start();
      s.repository.onDelete = () =>
          s.container.read(sessionExpiredSignalProvider).notify();

      expect(await s.controller.deleteAccount(password: 'x'), isNull);
      await pumpEventQueue();

      expect(s.wipeCalls, 1);
      expect((s.state as SignedOut).notice, AppTexts.deleteAccountDone);
    });

    test(
      'data lokal gagal dihapus: tetap keluar karena akun sudah hilang',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _verified);
        await s.start();
        s.wipeFails = true;

        expect(await s.controller.deleteAccount(password: 'x'), isNull);
        expect(s.state, isA<SignedOut>());
        expect(s.tokens.token, isNull);
      },
    );

    test('belum masuk: tidak memanggil server', () async {
      final _Setup s = _Setup();
      await s.start();

      final ApiException? error = await s.controller.deleteAccount(
        password: 'x',
      );

      expect(error, isNotNull);
      expect(s.repository.deletedWith, isEmpty);
    });
  });

  group('sesi berakhir (401)', () {
    test(
      'sinyal 401 menghapus data lokal dan kembali ke Masuk dengan pesan',
      () async {
        final _Setup s = _Setup(token: 'tok', profile: _verified);
        await s.start();

        s.container.read(sessionExpiredSignalProvider).notify();
        await pumpEventQueue();

        expect(s.wipeCalls, 1);
        expect(s.tokens.token, isNull);
        final SessionState state = s.state;
        expect(state, isA<SignedOut>());
        expect((state as SignedOut).notice, AppTexts.errorUnauthenticated);
      },
    );

    test('sinyal saat belum masuk diabaikan', () async {
      final _Setup s = _Setup();
      await s.start();

      s.container.read(sessionExpiredSignalProvider).notify();
      await pumpEventQueue();

      expect(s.wipeCalls, 0);
    });
  });
}
