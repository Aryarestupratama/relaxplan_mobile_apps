import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_providers.dart'
    show linksForOwnerProvider;
import 'package:relaxplan/features/attachments/state/attachment_view_providers.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/attachments/ui/link_open_dialog.dart';

/// Daftar lampiran satu pemilik (tugas atau catatan): satu baris per berkas
/// (ikon, nama, ukuran, "Buka") yang membuka Penampil Dokumen. Tidak tampil
/// bila tanpa lampiran.
class AttachmentsListSection extends ConsumerWidget {
  const AttachmentsListSection({
    super.key,
    required this.ownerType,
    required this.ownerId,
    this.showTitle = true,
    this.trailingGap = 0,
  });

  final String ownerType;
  final String ownerId;

  /// Judul "Lampiran" di atas daftar (dimatikan bila layar punya label sendiri).
  final bool showTitle;

  /// Jarak di bawah daftar; hanya diberikan saat daftar tampil.
  final double trailingGap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Attachment> files =
        ref
            .watch(
              attachmentsOfOwnerProvider((type: ownerType, id: ownerId)),
            )
            .value ??
        const <Attachment>[];
    final List<AttachmentLink> links =
        ref
            .watch(linksForOwnerProvider((type: ownerType, id: ownerId)))
            .value ??
        const <AttachmentLink>[];
    if (files.isEmpty && links.isEmpty) {
      return const SizedBox.shrink();
    }
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showTitle) ...<Widget>[
          Semantics(
            header: true,
            child: Text(AppTexts.detailAttachmentsTitle, style: text.h3),
          ),
          SizedBox(height: space.sm),
        ],
        for (final Attachment file in files) _AttachmentRow(file: file),
        for (final AttachmentLink link in links) _LinkListRow(link: link),
        if (trailingGap > 0) SizedBox(height: trailingGap),
      ],
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({required this.file});

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String detail = switch (file.transferState) {
      AttachmentTransfer.queued => AppTexts.detailAttachmentQueued,
      AttachmentTransfer.failed => AppTexts.detailAttachmentFailed,
      _ => AttachmentLabels.size(file.sizeBytes),
    };

    return Semantics(
      button: true,
      label: '${file.originalName}, $detail',
      excludeSemantics: true,
      onTap: () => context.push(AppRoutes.attachmentPath(file.id)),
      child: InkWell(
        key: ValueKey<String>('task_detail_attachment_${file.id}'),
        onTap: () => context.push(AppRoutes.attachmentPath(file.id)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  borderRadius: RbRadius.input,
                ),
                child: SizedBox(
                  width: RbSize.touchTarget,
                  height: RbSize.touchTarget,
                  child: Icon(RbIcons.file, color: colors.primary),
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      file.originalName,
                      style: text.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      detail,
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              Text(
                AppTexts.detailAttachmentOpen,
                style: text.button.copyWith(color: colors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu tautan di daftar Lampiran: ketuk membuka dialog Buka tautan.
class _LinkListRow extends StatelessWidget {
  const _LinkListRow({required this.link});

  final AttachmentLink link;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String shown = AttachmentLabels.linkDisplay(link.url);
    void open() => showLinkOpenDialog(
      context,
      url: link.url,
      description: link.description,
    );

    return Semantics(
      button: true,
      label: AppTexts.linkRowLabel(link.description, shown),
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        key: ValueKey<String>('task_detail_link_${link.id}'),
        onTap: open,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Row(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  borderRadius: RbRadius.input,
                ),
                child: SizedBox(
                  width: RbSize.touchTarget,
                  height: RbSize.touchTarget,
                  child: Icon(RbIcons.noteLink, color: colors.primary),
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      link.description,
                      style: text.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      shown,
                      style: text.caption.copyWith(color: colors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              Text(
                AppTexts.detailAttachmentOpen,
                style: text.button.copyWith(color: colors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
