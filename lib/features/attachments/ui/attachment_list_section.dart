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
import 'package:relaxplan/features/tasks/ui/task_form_parts.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';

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
    this.detailStyle = false,
    this.showCount = true,
    this.typeIcons = false,
    this.carded = false,
    this.boxed = false,
  });

  final String ownerType;
  final String ownerId;

  /// Judul "Lampiran" di atas daftar (dimatikan bila layar punya label sendiri).
  final bool showTitle;

  /// Jarak di bawah daftar; hanya diberikan saat daftar tampil.
  final double trailingGap;

  /// Gaya Detail tugas (mockup 12): jumlah di kanan judul, garis pemisah,
  /// dan panah menggantikan "Buka".
  final bool detailStyle;

  /// Jumlah di kanan judul pada [detailStyle].
  final bool showCount;

  /// Ikon berkas dibedakan menurut jenis: gambar atau dokumen (mockup 34).
  final bool typeIcons;

  /// Daftar di dalam kartu putih berjudul (Detail tugas).
  final bool carded;

  /// Judul kecil di luar, baris di dalam panel putih (Detail catatan).
  final bool boxed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Attachment> files =
        ref
            .watch(attachmentsOfOwnerProvider((type: ownerType, id: ownerId)))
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

    final List<Widget> rows = <Widget>[
      for (final Attachment file in files)
        _AttachmentRow(
          file: file,
          detailStyle: detailStyle,
          icon: !typeIcons
              ? RbIcons.file
              : file.mime.startsWith('image/')
              ? RbIcons.fileImage
              : RbIcons.fileText,
        ),
      for (final AttachmentLink link in links)
        _LinkListRow(link: link, detailStyle: detailStyle),
    ];

    if (carded) {
      return TaskFormGroup(
        title: AppTexts.detailAttachmentsTitle,
        count: files.length + links.length,
        divided: true,
        children: <Widget>[
          for (final Widget row in rows)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.lg,
                vertical: space.xs,
              ),
              child: row,
            ),
        ],
      );
    }

    if (boxed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              AppTexts.detailAttachmentsTitle,
              style: text.small.copyWith(
                color: context.rbColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: space.sm),
          SoftPanel(
            child: Column(
              children: <Widget>[
                for (final (int i, Widget row) in rows.indexed) ...<Widget>[
                  if (i > 0)
                    Divider(
                      height: RbSize.borderWidth,
                      thickness: RbSize.borderWidth,
                      color: context.rbColors.hairline,
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: space.md,
                      vertical: space.sm,
                    ),
                    child: row,
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showTitle) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(AppTexts.detailAttachmentsTitle, style: text.h3),
                ),
              ),
              if (detailStyle && showCount)
                Text('${files.length + links.length}', style: text.small),
            ],
          ),
          SizedBox(height: space.sm),
        ],
        for (final Widget row in rows) ...<Widget>[
          if (detailStyle) ...<Widget>[
            Padding(
              padding: EdgeInsets.symmetric(vertical: space.xs),
              child: row,
            ),
            Divider(
              height: RbSize.borderWidth,
              thickness: RbSize.borderWidth,
              color: context.rbColors.hairline,
            ),
          ] else
            row,
        ],
        if (trailingGap > 0) SizedBox(height: trailingGap),
      ],
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({
    required this.file,
    required this.detailStyle,
    required this.icon,
  });

  final Attachment file;
  final IconData icon;
  final bool detailStyle;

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
                  color: colors.soft,
                  borderRadius: RbRadius.input,
                ),
                child: SizedBox(
                  width: detailStyle
                      ? RbSize.settingsIconBox
                      : RbSize.touchTarget,
                  height: detailStyle
                      ? RbSize.settingsIconBox
                      : RbSize.touchTarget,
                  child: Icon(icon, color: colors.primary),
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      file.originalName,
                      style: detailStyle
                          ? text.small.copyWith(color: colors.text)
                          : text.body,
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
              _OpenMark(detailStyle: detailStyle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu tautan di daftar Lampiran: ketuk membuka dialog Buka tautan.
class _LinkListRow extends StatelessWidget {
  const _LinkListRow({required this.link, required this.detailStyle});

  final AttachmentLink link;
  final bool detailStyle;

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
                  color: colors.soft,
                  borderRadius: RbRadius.input,
                ),
                child: SizedBox(
                  width: detailStyle
                      ? RbSize.settingsIconBox
                      : RbSize.touchTarget,
                  height: detailStyle
                      ? RbSize.settingsIconBox
                      : RbSize.touchTarget,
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
                      style: detailStyle
                          ? text.small.copyWith(color: colors.text)
                          : text.body,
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
              _OpenMark(detailStyle: detailStyle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Penanda bisa dibuka di ujung baris.
class _OpenMark extends StatelessWidget {
  const _OpenMark({required this.detailStyle});

  final bool detailStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return detailStyle
        ? Icon(
            RbIcons.chevronRight,
            size: RbSize.iconSmall,
            color: colors.textSecondary,
          )
        : Text(
            AppTexts.detailAttachmentOpen,
            style: context.rbText.button.copyWith(color: colors.primary),
          );
  }
}
