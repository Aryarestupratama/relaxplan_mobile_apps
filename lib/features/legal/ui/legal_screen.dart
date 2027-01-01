import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/legal/data/legal_document.dart';
import 'package:relaxplan/features/legal/data/legal_kind.dart';
import 'package:relaxplan/features/legal/state/legal_providers.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';

/// Ketentuan penggunaan dan Kebijakan privasi (FR-P003). Teks dibaca dari
/// aset di perangkat, jadi layar ini bekerja tanpa internet dan sebelum
/// masuk; tidak ada status offline atau kosong.
class LegalScreen extends ConsumerWidget {
  const LegalScreen({required this.kind, super.key});

  final LegalKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<LegalDocument> document = ref.watch(
      legalDocumentProvider(kind),
    );
    final space = context.rbSpace;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: document.when(
          // Aset lokal tampil seketika; tanpa spinner penuh layar.
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stackTrace) => Padding(
            padding: EdgeInsets.all(space.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.legalLoadFailed,
              onRetry: () => ref.invalidate(legalDocumentProvider(kind)),
            ),
          ),
          data: (LegalDocument doc) => _LegalBody(document: doc, kind: kind),
        ),
      ),
    );
  }
}

const String _updatedPrefix = 'Diperbarui:';

class _LegalBody extends StatelessWidget {
  const _LegalBody({required this.document, required this.kind});

  final LegalDocument document;
  final LegalKind kind;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;

    Widget block(LegalBlock item) {
      switch (item) {
        case LegalHeading():
          return Padding(
            padding: EdgeInsets.only(top: space.lg, bottom: space.sm),
            child: Semantics(
              header: true,
              child: Text(item.text, style: text.h3),
            ),
          );
        case LegalParagraph():
          return Padding(
            padding: EdgeInsets.only(bottom: space.md),
            child: Text(item.text, style: text.body),
          );
        case LegalBullet():
          return Padding(
            padding: EdgeInsets.only(bottom: space.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(right: space.sm),
                  child: ExcludeSemantics(
                    child: Text(
                      '\u2022',
                      style: text.body.copyWith(color: colors.primary),
                    ),
                  ),
                ),
                Expanded(child: Text(item.text, style: text.body)),
              ],
            ),
          );
      }
    }

    // Baris "Diperbarui: <tanggal>" tampil sebagai keterangan di bawah judul
    // (mockup Syarat & ketentuan), bukan sebagai paragraf.
    final List<LegalBlock> blocks = document.blocks;
    String? updated;
    if (blocks.isNotEmpty &&
        blocks.first is LegalParagraph &&
        blocks.first.text.startsWith(_updatedPrefix)) {
      updated = blocks.first.text.substring(_updatedPrefix.length).trim();
    }
    final Iterable<LegalBlock> rest = updated == null ? blocks : blocks.skip(1);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        space.guestPadding,
        space.sm,
        space.guestPadding,
        space.xxxl,
      ),
      children: <Widget>[
        Semantics(header: true, child: Text(document.title, style: text.h1)),
        if (updated != null)
          Padding(
            padding: EdgeInsets.only(top: space.sm),
            child: Text(
              AppTexts.legalUpdated(updated),
              key: const Key('legal_updated'),
              style: text.small,
            ),
          ),
        if (kind == LegalKind.privacy)
          Padding(
            padding: EdgeInsets.only(top: space.lg),
            child: Column(
              key: const Key('legal_summary'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(AppTexts.privacySummaryLabel, style: text.small),
                    SizedBox(height: space.xs),
                    Text(
                      AppTexts.privacySummary,
                      style: text.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                SizedBox(height: space.md),
                Divider(height: 1, color: colors.hairline),
              ],
            ),
          ),
        ...rest.map(block),
      ],
    );
  }
}
