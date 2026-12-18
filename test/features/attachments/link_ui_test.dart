import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/attachments/data/attachment_quota.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/state/attachment_quota_provider.dart';
import 'package:relaxplan/features/attachments/state/link_opener.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/attachments/ui/link_open_dialog.dart';
import 'package:relaxplan/features/attachments/ui/task_attachments_sheet.dart';

const int _mb = 1024 * 1024;

class _FakeOpener implements LinkOpener {
  _FakeOpener(this.result);

  final bool result;
  Uri? opened;

  @override
  Future<bool> open(Uri uri) async {
    opened = uri;
    return result;
  }
}

AttachmentQuota _fullQuota() => const AttachmentQuota(
  usedBytes: 50 * _mb,
  limitBytes: 50 * _mb,
  fileMaxBytes: 5 * _mb,
  perItemMax: 3,
  linksPerItemMax: 10,
);

Future<void> _pump(
  WidgetTester tester, {
  required Widget Function(BuildContext) body,
  List<Override> overrides = const <Override>[],
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: RbTheme.light(),
        home: Builder(builder: (context) => Scaffold(body: body(context))),
      ),
    ),
  );
}

void main() {
  test('AttachmentLabels.megabytes dan linkDisplay', () {
    expect(AttachmentLabels.megabytes(50 * _mb), '50 MB');
    expect(AttachmentLabels.megabytes(49 * _mb + _mb ~/ 2), '49,5 MB');
    expect(
      AttachmentLabels.linkDisplay('https://drive.example.com/modul-termo'),
      'drive.example.com/modul-termo',
    );
    expect(AttachmentLabels.linkDisplay('https://a.example/'), 'a.example');
  });

  testWidgets('kuota penuh: kartu Penyimpanan, simpan tautan, daftar', (
    tester,
  ) async {
    AttachmentSelection? result;
    await _pump(
      tester,
      overrides: <Override>[
        attachmentQuotaProvider.overrideWith((ref) async => _fullQuota()),
      ],
      body: (context) => TextButton(
        onPressed: () async {
          result = await showTaskAttachmentsSheet(
            context,
            existing: const [],
            selection: const AttachmentSelection(),
          );
        },
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task_attachments_storage')), findsOneWidget);
    expect(find.text('50 MB dari 50 MB'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task_attachments_save_link')));
    await tester.pumpAndSettle();

    // Tautan tanpa skema ditolak; pesan tampil tanpa warna merah.
    await tester.enterText(
      find.byKey(const Key('link_form_url')),
      'drive.example.com/x',
    );
    await tester.enterText(
      find.byKey(const Key('link_form_description')),
      'Modul praktikum bab 3',
    );
    await tester.tap(find.byKey(const Key('link_form_save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('link_form_problem')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('link_form_url')),
      'https://drive.example.com/modul-termodinamika',
    );
    await tester.tap(find.byKey(const Key('link_form_save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task_link_staged_0')), findsOneWidget);
    expect(find.text('Tautan (1 dari 10)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task_attachments_done')));
    await tester.pumpAndSettle();
    expect(result?.stagedLinks.single.description, 'Modul praktikum bab 3');
  });

  testWidgets('kuota belum penuh: kartu tanpa keterangan penuh', (
    tester,
  ) async {
    await _pump(
      tester,
      overrides: <Override>[
        attachmentQuotaProvider.overrideWith(
          (ref) async => const AttachmentQuota(
            usedBytes: _mb,
            limitBytes: 50 * _mb,
            fileMaxBytes: 5 * _mb,
            perItemMax: 3,
            linksPerItemMax: 10,
          ),
        ),
      ],
      body: (context) => TextButton(
        onPressed: () => showTaskAttachmentsSheet(
          context,
          existing: const [],
          selection: const AttachmentSelection(),
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task_attachments_storage')), findsOneWidget);
    expect(
      find.text('Penyimpanan penuh. Kamu masih bisa menyimpan tautan.'),
      findsNothing,
    );
    expect(
      find.byKey(const Key('task_attachments_save_link')),
      findsOneWidget,
    );
  });

  testWidgets('pemakaian belum diketahui: kartu disembunyikan', (tester) async {
    await _pump(
      tester,
      overrides: <Override>[
        attachmentQuotaProvider.overrideWith(
          (ref) async => const AttachmentQuota.fallback(),
        ),
      ],
      body: (context) => TextButton(
        onPressed: () => showTaskAttachmentsSheet(
          context,
          existing: const [],
          selection: const AttachmentSelection(),
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    // Pemakaian belum diketahui: kartu tetap tampil dengan "–" (OQ-P90).
    expect(find.byKey(const Key('task_attachments_storage')), findsOneWidget);
    expect(find.text(AppTexts.storageUnknown), findsOneWidget);
    expect(find.textContaining('0 MB'), findsNothing);
  });

  testWidgets('batas 10 tautan: spanduk tampil dan Tambah nonaktif', (
    tester,
  ) async {
    final AttachmentSelection ten = AttachmentSelection(
      stagedLinks: <StagedLink>[
        for (int i = 0; i < 10; i++)
          StagedLink(url: 'https://a.example/$i', description: 'T$i'),
      ],
    );
    await _pump(
      tester,
      body: (context) => TextButton(
        onPressed: () => showTaskAttachmentsSheet(
          context,
          existing: const [],
          selection: ten,
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('link_limit_banner')), findsOneWidget);
    expect(find.byKey(const Key('task_attachments_save_link')), findsNothing);
    final TextButton add = tester.widget(
      find.byKey(const Key('link_add_button')),
    );
    expect(add.onPressed, isNull);
  });

  testWidgets('dialog Buka tautan: berhasil menutup dialog', (tester) async {
    final _FakeOpener opener = _FakeOpener(true);
    await _pump(
      tester,
      overrides: <Override>[linkOpenerProvider.overrideWithValue(opener)],
      body: (context) => TextButton(
        onPressed: () => showLinkOpenDialog(
          context,
          url: 'https://drive.example.com/modul',
          description: 'Modul praktikum bab 3',
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('drive.example.com/modul'), findsOneWidget);

    await tester.tap(find.byKey(const Key('link_open_confirm')));
    await tester.pumpAndSettle();
    expect(opener.opened.toString(), 'https://drive.example.com/modul');
    expect(find.byKey(const Key('link_open_dialog')), findsNothing);
  });

  testWidgets('dialog Buka tautan: gagal menampilkan Salin tautan', (
    tester,
  ) async {
    await _pump(
      tester,
      overrides: <Override>[
        linkOpenerProvider.overrideWithValue(_FakeOpener(false)),
      ],
      body: (context) => TextButton(
        onPressed: () => showLinkOpenDialog(
          context,
          url: 'https://drive.example.com/modul',
          description: 'Modul',
        ),
        child: const Text('buka'),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('link_open_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('link_open_failed')), findsOneWidget);
    expect(find.byKey(const Key('link_open_copy')), findsOneWidget);
    expect(find.byKey(const Key('link_open_dialog')), findsOneWidget);
  });
}
