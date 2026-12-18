import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/legal/data/legal_document.dart';
import 'package:relaxplan/features/legal/data/legal_kind.dart';
import 'package:relaxplan/features/legal/state/legal_providers.dart';
import 'package:relaxplan/features/legal/ui/legal_screen.dart';

Future<void> _pump(
  WidgetTester tester,
  LegalKind kind,
  Future<String> Function(String path) loader,
) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [assetTextLoaderProvider.overrideWithValue(loader)],
      child: MaterialApp(
        theme: RbTheme.light(),
        locale: const Locale('id'),
        supportedLocales: const <Locale>[Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: LegalScreen(kind: kind),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('LegalScreen', () {
    testWidgets('menampilkan judul, bagian, paragraf, dan butir', (
      tester,
    ) async {
      String? requested;
      await _pump(tester, LegalKind.terms, (String path) async {
        requested = path;
        return '# Ketentuan uji\n\n## Bagian satu\nIsi paragraf.\n- butir uji\n';
      });

      expect(requested, 'assets/texts/terms.md');
      expect(find.text('Ketentuan uji'), findsOneWidget);
      expect(find.text('Bagian satu'), findsOneWidget);
      expect(find.text('Isi paragraf.'), findsOneWidget);
      expect(find.text('butir uji'), findsOneWidget);
    });

    testWidgets('baris Diperbarui tampil sebagai keterangan di bawah judul', (
      tester,
    ) async {
      await _pump(tester, LegalKind.terms, (String path) async {
        return '# Ketentuan uji\n\nDiperbarui: 8 Desember 2026\n\nIsi.\n';
      });

      expect(find.text('Terakhir diperbarui 8 Desember 2026'), findsOneWidget);
      expect(find.text('Diperbarui: 8 Desember 2026'), findsNothing);
      expect(find.text('Isi.'), findsOneWidget);
    });

    testWidgets('kebijakan privasi membaca berkas privasi', (tester) async {
      String? requested;
      await _pump(tester, LegalKind.privacy, (String path) async {
        requested = path;
        return '# Privasi uji\n';
      });

      expect(requested, 'assets/texts/privacy.md');
      expect(find.text('Privasi uji'), findsOneWidget);
    });

    testWidgets('berkas gagal dibaca: pesan ramah dan Coba lagi', (
      tester,
    ) async {
      await _pump(
        tester,
        LegalKind.terms,
        (String path) async => throw Exception('hilang'),
      );

      expect(find.text(AppTexts.legalLoadFailed), findsOneWidget);
      expect(find.text(AppTexts.retry), findsOneWidget);
    });
  });

  group('berkas aset teks hukum', () {
    for (final LegalKind kind in LegalKind.values) {
      test('${kind.name}: ada, berjudul, dan tanpa data nyata', () {
        final String source = File(kind.assetPath).readAsStringSync();
        final LegalDocument doc = LegalDocument.parse(source);

        expect(doc.title, isNotEmpty);
        expect(doc.blocks.whereType<LegalHeading>(), isNotEmpty);
        expect(source, isNot(contains('@')));
        expect(source, isNot(contains('http')));
      });
    }

    testWidgets('Kebijakan privasi memuat kartu Singkatnya, Syarat tidak', (
      tester,
    ) async {
      await _pump(tester, LegalKind.privacy, (String path) async {
        return '# Privasi uji\n\nIsi.\n';
      });
      expect(find.byKey(const Key('legal_summary')), findsOneWidget);
      expect(find.text(AppTexts.privacySummary), findsOneWidget);
    });

    testWidgets('Syarat & ketentuan tanpa kartu Singkatnya', (tester) async {
      await _pump(tester, LegalKind.terms, (String path) async {
        return '# Ketentuan uji\n\nIsi.\n';
      });
      expect(find.byKey(const Key('legal_summary')), findsNothing);
    });
  });
}
