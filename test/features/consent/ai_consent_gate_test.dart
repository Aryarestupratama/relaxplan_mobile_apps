import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/consent/data/ai_consent_repository.dart';
import 'package:relaxplan/features/consent/data/ai_consent_snapshot.dart';
import 'package:relaxplan/features/consent/state/ai_consent_controller.dart';
import 'package:relaxplan/features/consent/ui/ai_consent_gate.dart';

class _FakeRepository implements AiConsentRepository {
  _FakeRepository({required this.granted});

  bool granted;
  Object? fetchError;
  Object? acceptError;
  int fetches = 0;
  int accepts = 0;

  @override
  Future<AiConsentSnapshot> fetch() async {
    fetches++;
    final Object? error = fetchError;
    if (error != null) {
      throw error;
    }
    return AiConsentSnapshot(
      document: const AiConsentDocument(
        title: 'Judul consent uji',
        text: 'Isi consent uji yang menyebut penyedia AI pihak ketiga.',
        version: 1,
      ),
      state: AiConsentState(
        granted: granted,
        acceptedVersion: granted ? 1 : null,
        requiredVersion: 1,
      ),
    );
  }

  @override
  Future<AiConsentState> accept() async {
    accepts++;
    final Object? error = acceptError;
    if (error != null) {
      throw error;
    }
    granted = true;
    return const AiConsentState(
      granted: true,
      acceptedVersion: 1,
      requiredVersion: 1,
    );
  }
}

const ApiException _offline = ApiException(
  kind: ApiErrorKind.offline,
  message: AppTexts.errorOffline,
);

Future<void> _pump(
  WidgetTester tester,
  _FakeRepository repository, {
  VoidCallback? onDeclined,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [aiConsentRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: RbTheme.light(),
        locale: const Locale('id'),
        supportedLocales: const <Locale>[Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: AiConsentGate(
            onDeclined: onDeclined ?? () {},
            child: const Text('Isi fitur AI'),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('AiConsentGate', () {
    testWidgets('sudah setuju: langsung menampilkan isi fitur', (tester) async {
      await _pump(tester, _FakeRepository(granted: true));

      expect(find.text('Isi fitur AI'), findsOneWidget);
      expect(find.byKey(const Key('consent_accept')), findsNothing);
    });

    testWidgets('belum setuju: teks dari server tampil, isi fitur tertahan', (
      tester,
    ) async {
      await _pump(tester, _FakeRepository(granted: false));

      expect(find.text('Judul consent uji'), findsOneWidget);
      expect(find.textContaining('penyedia AI pihak ketiga'), findsOneWidget);
      expect(find.text(AppTexts.consentAccept), findsOneWidget);
      expect(find.text(AppTexts.consentDecline), findsOneWidget);
      expect(find.text('Isi fitur AI'), findsNothing);
    });

    testWidgets('Setuju: mencatat lalu membuka isi fitur', (tester) async {
      final _FakeRepository repository = _FakeRepository(granted: false);
      await _pump(tester, repository);

      await tester.tap(find.byKey(const Key('consent_accept')));
      await tester.pump();
      await tester.pump();

      expect(repository.accepts, 1);
      expect(find.text('Isi fitur AI'), findsOneWidget);
    });

    testWidgets('Nanti saja: memanggil onDeclined tanpa mencatat', (
      tester,
    ) async {
      final _FakeRepository repository = _FakeRepository(granted: false);
      int declined = 0;
      await _pump(tester, repository, onDeclined: () => declined++);

      await tester.tap(find.byKey(const Key('consent_decline')));
      await tester.pump();

      expect(declined, 1);
      expect(repository.accepts, 0);
      expect(find.text('Isi fitur AI'), findsNothing);
    });

    testWidgets('gagal mencatat: pesan tampil, teks tetap, bisa coba lagi', (
      tester,
    ) async {
      final _FakeRepository repository = _FakeRepository(granted: false)
        ..acceptError = _offline;
      await _pump(tester, repository);

      await tester.tap(find.byKey(const Key('consent_accept')));
      await tester.pump();
      await tester.pump();

      expect(find.text(AppTexts.errorOffline), findsOneWidget);
      expect(find.text('Judul consent uji'), findsOneWidget);
      expect(find.text('Isi fitur AI'), findsNothing);

      repository.acceptError = null;
      await tester.tap(find.byKey(const Key('consent_accept')));
      await tester.pump();
      await tester.pump();

      expect(repository.accepts, 2);
      expect(find.text('Isi fitur AI'), findsOneWidget);
    });

    testWidgets('gagal memuat (offline): pesan dan "Coba lagi" memuat ulang', (
      tester,
    ) async {
      final _FakeRepository repository = _FakeRepository(granted: false)
        ..fetchError = _offline;
      await _pump(tester, repository);

      expect(find.text(AppTexts.errorOffline), findsOneWidget);
      expect(find.text('Isi fitur AI'), findsNothing);

      repository.fetchError = null;
      await tester.tap(find.text(AppTexts.retry));
      await tester.pump();
      await tester.pump();

      expect(repository.fetches, 2);
      expect(find.text('Judul consent uji'), findsOneWidget);
    });
  });
}
