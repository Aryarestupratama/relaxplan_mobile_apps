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
          data: (LegalDocument doc) => _LegalBody(document: doc),
        ),
      ),
    );
  }
}

class _LegalBody extends StatelessWidget {
  const _LegalBody({required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;

    Widget block(LegalBlock item) {
      switch (item) {
        case LegalHeading():
          return Padding(
            padding: EdgeInsets.only(top: space.xl, bottom: space.sm),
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

    return ListView(
      padding: EdgeInsets.fromLTRB(
        space.guestPadding,
        space.sm,
        space.guestPadding,
        space.xxxl,
      ),
      children: <Widget>[
        Semantics(header: true, child: Text(document.title, style: text.h1)),
        ...document.blocks.map(block),
      ],
    );
  }
}
