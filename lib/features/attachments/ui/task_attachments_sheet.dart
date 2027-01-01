import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_quota.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_picker.dart';
import 'package:relaxplan/features/attachments/state/attachment_providers.dart';
import 'package:relaxplan/features/attachments/state/attachment_quota_provider.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/attachments/ui/link_form_sheet.dart';
import 'package:relaxplan/features/attachments/ui/link_open_dialog.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Membuka sheet Lampiran (mockup P101) di atas formulir tugas.
///
/// [existing] adalah lampiran yang sudah tersimpan (kosong untuk tugas
/// baru); [selection] adalah isian sheet ini sebelumnya. Mengembalikan null
/// bila ditutup tanpa perubahan; panah kembali dan "Selesai" sama-sama
/// mengembalikan isian terakhir. [ownerId] kosong untuk tugas atau catatan
/// baru (belum ada tautan tersimpan).
Future<AttachmentSelection?> showTaskAttachmentsSheet(
  BuildContext context, {
  required List<Attachment> existing,
  required AttachmentSelection selection,
  String ownerType = AttachmentOwner.task,
  String? ownerId,
}) {
  return showModalBottomSheet<AttachmentSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // Pengurangan gerak: sheet langsung tampil (RULE-P055).
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _TaskAttachmentsSheet(
      existing: existing,
      selection: selection,
      ownerType: ownerType,
      ownerId: ownerId,
    ),
  );
}

class _TaskAttachmentsSheet extends ConsumerStatefulWidget {
  const _TaskAttachmentsSheet({
    required this.existing,
    required this.selection,
    required this.ownerType,
    required this.ownerId,
  });

  final List<Attachment> existing;
  final AttachmentSelection selection;
  final String ownerType;
  final String? ownerId;

  @override
  ConsumerState<_TaskAttachmentsSheet> createState() =>
      _TaskAttachmentsSheetState();
}

class _TaskAttachmentsSheetState extends ConsumerState<_TaskAttachmentsSheet> {
  late List<StagedAttachment> _staged;
  late Set<String> _removed;
  late List<StagedLink> _stagedLinks;
  late Set<String> _removedLinks;
  AttachmentProblem? _problem;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _staged = List<StagedAttachment>.of(widget.selection.staged);
    _removed = Set<String>.of(widget.selection.removedIds);
    _stagedLinks = List<StagedLink>.of(widget.selection.stagedLinks);
    _removedLinks = Set<String>.of(widget.selection.removedLinkIds);
  }

  /// Tautan tersimpan pemilik ini yang belum dilepas.
  List<AttachmentLink> get _savedLinks {
    final String? id = widget.ownerId;
    if (id == null) {
      return const <AttachmentLink>[];
    }
    final List<AttachmentLink> all =
        ref
            .watch(linksForOwnerProvider((type: widget.ownerType, id: id)))
            .value ??
        const <AttachmentLink>[];
    return <AttachmentLink>[
      for (final AttachmentLink l in all)
        if (!_removedLinks.contains(l.id)) l,
    ];
  }

  Future<void> _addLink(int usedCount) async {
    final StagedLink? link = await showLinkFormSheet(
      context,
      usedCount: usedCount,
    );
    if (link == null || !mounted) {
      return;
    }
    setState(() => _stagedLinks = <StagedLink>[..._stagedLinks, link]);
  }

  List<Attachment> get _keptExisting => <Attachment>[
    for (final Attachment a in widget.existing)
      if (!_removed.contains(a.id)) a,
  ];

  int get _count => _keptExisting.length + _staged.length;

  Future<void> _pick() async {
    if (_picking) {
      return;
    }
    setState(() => _picking = true);
    final List<PickedAttachment> picked;
    try {
      picked = await ref.read(attachmentPickerProvider).pick();
    } on Object {
      if (mounted) {
        setState(() {
          _picking = false;
          _problem = AttachmentProblem.fileUnreadable;
        });
      }
      return;
    }
    if (!mounted) {
      return;
    }
    final List<StagedAttachment> next = List<StagedAttachment>.of(_staged);
    AttachmentProblem? problem;
    for (final PickedAttachment file in picked) {
      final String name = cleanAttachmentName(
        file.name,
        maxChars: AppConstants.attachmentNameMaxChars,
      );
      final AttachmentProblem? issue = AttachmentStaging.check(
        name: name,
        sizeBytes: file.sizeBytes,
        currentCount: _keptExisting.length + next.length,
        maxBytes: AppConstants.attachmentFileMaxBytes,
        maxCount: AppConstants.attachmentsPerItem,
      );
      if (issue != null) {
        problem ??= issue;
        continue;
      }
      next.add(
        StagedAttachment(
          path: file.path,
          name: name,
          sizeBytes: file.sizeBytes,
        ),
      );
    }
    setState(() {
      _staged = next;
      _problem = problem;
      _picking = false;
    });
  }

  void _finish() {
    Navigator.of(context).pop(
      AttachmentSelection(
        staged: _staged,
        removedIds: _removed,
        stagedLinks: _stagedLinks,
        removedLinkIds: _removedLinks,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final AttachmentQuota? quota = ref.watch(attachmentQuotaProvider).value;
    final bool storageFull = quota != null && quota.remainingBytes <= 0;
    // Nilai cadangan berarti pemakaian belum diketahui (offline); kartu tetap
    // tampil dengan "–", bukan angka yang bisa keliru (OQ-P90).
    final bool usageKnown =
        quota != null && !identical(quota, const AttachmentQuota.fallback());
    final bool full = _count >= AppConstants.attachmentsPerItem || storageFull;
    final AttachmentProblem? problem = _problem;
    final List<Attachment> kept = _keptExisting;
    final List<AttachmentLink> savedLinks = _savedLinks;
    final int linkCount = savedLinks.length + _stagedLinks.length;
    final bool linkLimit = linkCount >= AppConstants.linksPerItem;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(
              left: space.sm,
              right: space.screenPadding,
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  key: const Key('task_attachments_back'),
                  tooltip: AppTexts.back,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: _finish,
                  icon: Icon(RbIcons.back, color: colors.primary),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(AppTexts.attachmentsTitle, style: text.h3),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _Group(
                    children: <Widget>[
                      _PickRow(
                        key: const Key('task_attachments_zone'),
                        storageFull: storageFull,
                        onTap: (full || _picking) ? null : _pick,
                      ),
                      if (linkLimit)
                        const _LinkLimitRow(key: Key('link_limit_banner'))
                      else
                        _SaveLinkRow(onTap: () => _addLink(linkCount)),
                    ],
                  ),
                  if (problem != null)
                    Semantics(
                      liveRegion: true,
                      container: true,
                      child: Padding(
                        key: const Key('task_attachments_problem'),
                        padding: EdgeInsets.only(top: space.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              RbIcons.errorField,
                              size: RbSize.iconSmall,
                              color: colors.danger,
                            ),
                            SizedBox(width: space.xs),
                            Expanded(
                              child: Text(
                                AttachmentLabels.problem(problem),
                                style: text.small.copyWith(
                                  color: colors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_count > 0) ...<Widget>[
                    _ListTitle(AppTexts.attachmentsListTitle(_count)),
                    _Group(
                      children: <Widget>[
                        for (final Attachment a in kept)
                          _FileRow(
                            key: Key('task_attachment_saved_${a.id}'),
                            name: a.originalName,
                            sizeBytes: a.sizeBytes,
                            onRemove: () => setState(() {
                              _removed = <String>{..._removed, a.id};
                              _problem = null;
                            }),
                          ),
                        for (int i = 0; i < _staged.length; i++)
                          _FileRow(
                            key: Key('task_attachment_staged_$i'),
                            name: _staged[i].name,
                            sizeBytes: _staged[i].sizeBytes,
                            onRemove: () => setState(() {
                              _staged = <StagedAttachment>[
                                for (int j = 0; j < _staged.length; j++)
                                  if (j != i) _staged[j],
                              ];
                              _problem = null;
                            }),
                          ),
                      ],
                    ),
                  ],
                  if (linkCount > 0) ...<Widget>[
                    _ListTitle(
                      linkLimit
                          ? AppTexts.linksListTitle(
                              linkCount,
                              AppConstants.linksPerItem,
                            )
                          : AppTexts.linksListCount(linkCount),
                    ),
                    _Group(
                      children: <Widget>[
                        for (final AttachmentLink l in savedLinks)
                          _LinkRow(
                            key: Key('task_link_saved_${l.id}'),
                            description: l.description,
                            url: l.url,
                            onRemove: () => setState(
                              () => _removedLinks = <String>{
                                ..._removedLinks,
                                l.id,
                              },
                            ),
                          ),
                        for (int i = 0; i < _stagedLinks.length; i++)
                          _LinkRow(
                            key: Key('task_link_staged_$i'),
                            description: _stagedLinks[i].description,
                            url: _stagedLinks[i].url,
                            onRemove: () => setState(() {
                              _stagedLinks = <StagedLink>[
                                for (int j = 0; j < _stagedLinks.length; j++)
                                  if (j != i) _stagedLinks[j],
                              ];
                            }),
                          ),
                      ],
                    ),
                  ],
                  // Sheet kosong diberi ruang agar tidak terlalu pendek.
                  SizedBox(
                    height: _count == 0 && linkCount == 0
                        ? space.xxxl * 2
                        : space.lg,
                  ),
                  _StorageBar(quota: usageKnown ? quota : null),
                ],
              ),
            ),
          ),
          // Menempel di bawah, di luar area gulir (mockup).
          Divider(height: 1, color: colors.hairline),
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.md,
              space.screenPadding,
              space.lg,
            ),
            child: TapShrink(
              child: FilledButton(
                key: const Key('task_attachments_done'),
                onPressed: _finish,
                child: const Text(AppTexts.attachmentsDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kelompok baris berlatar abu muda dengan pemisah putih.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Material(
      color: colors.surfaceAlt,
      borderRadius: RbRadius.card,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: colors.card),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ListTitle extends StatelessWidget {
  const _ListTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.only(top: space.lg, bottom: space.sm),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: context.rbText.small.copyWith(
            color: context.rbColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Isi satu baris: kotak ikon, judul, keterangan, dan ujung kanan.
class _RowContent extends StatelessWidget {
  const _RowContent({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.enabled = true,
    this.trailing,
    this.semanticsLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final Widget? trailing;

  /// Mengganti bacaan judul dan keterangan bagi pembaca layar.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Widget? end = trailing;

    return Padding(
      padding: EdgeInsets.fromLTRB(space.md, space.sm, space.xs, space.sm),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: enabled ? colors.soft : colors.border,
              borderRadius: RbRadius.input,
            ),
            child: SizedBox.square(
              dimension: RbSize.circleButton,
              child: Icon(
                icon,
                size: RbSize.iconSmall,
                color: enabled ? colors.primary : colors.textSecondary,
              ),
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Semantics(
              label: semanticsLabel,
              excludeSemantics: semanticsLabel != null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: text.small.copyWith(
                      color: enabled ? colors.text : colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: text.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          ?end,
        ],
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rbSpace.sm),
      child: Icon(
        RbIcons.chevronRight,
        size: RbSize.iconSmall,
        color: context.rbColors.primary,
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    super.key,
    required this.name,
    required this.sizeBytes,
    required this.onRemove,
  });

  final String name;
  final int sizeBytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return _RowContent(
      icon: RbIcons.fileText,
      title: name,
      subtitle: AttachmentLabels.size(sizeBytes),
      trailing: IconButton(
        tooltip: AppTexts.attachmentsRemove(name),
        constraints: const BoxConstraints(
          minWidth: RbSize.touchTarget,
          minHeight: RbSize.touchTarget,
        ),
        onPressed: onRemove,
        icon: Icon(
          RbIcons.close,
          size: RbSize.iconSmall,
          color: context.rbColors.primary,
        ),
      ),
    );
  }
}

/// Baris pilih berkas; berubah saat kuota habis.
class _PickRow extends StatelessWidget {
  const _PickRow({super.key, required this.storageFull, required this.onTap});

  final bool storageFull;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String title = storageFull
        ? AppTexts.storageFullTitle
        : AppTexts.attachmentsPickZone;
    final String note = storageFull
        ? AppTexts.storageFullHint
        : AppTexts.attachmentsPickHint(AttachmentLabels.maxMb);

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$title. $note',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: _RowContent(
          icon: RbIcons.attachment,
          title: title,
          subtitle: note,
          enabled: !storageFull,
          trailing: storageFull ? null : const _Chevron(),
        ),
      ),
    );
  }
}

/// Pemakaian penyimpanan: satu baris teks dan garis tipis.
class _StorageBar extends StatelessWidget {
  const _StorageBar({required this.quota});

  /// Null bila pemakaian belum diketahui: tampil "–", tanpa angka.
  final AttachmentQuota? quota;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final AttachmentQuota? q = quota;
    final String amount = q == null
        ? AppTexts.storageUnknown
        : AppTexts.storageOf(
            AttachmentLabels.megabytes(q.usedBytes),
            AttachmentLabels.megabytes(q.limitBytes),
          );
    final double value = q == null
        ? 0
        : q.limitBytes <= 0
        ? 1
        : (q.usedBytes / q.limitBytes).clamp(0.0, 1.0);

    return Column(
      key: const Key('task_attachments_storage'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('${AppTexts.storageLabel} $amount', style: context.rbText.caption),
        SizedBox(height: context.rbSpace.xs),
        ClipRRect(
          borderRadius: RbRadius.pill,
          child: LinearProgressIndicator(
            value: value,
            minHeight: 4,
            color: value >= 1 ? colors.warning : colors.primary,
            backgroundColor: colors.surfaceAlt,
          ),
        ),
      ],
    );
  }
}

/// Baris "Simpan tautan > Tanpa memakai kuota."
class _SaveLinkRow extends StatelessWidget {
  const _SaveLinkRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${AppTexts.linkSaveTitle}. ${AppTexts.linkSaveSubtitle}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: const Key('task_attachments_save_link'),
        onTap: onTap,
        child: const _RowContent(
          icon: RbIcons.noteLink,
          title: AppTexts.linkSaveTitle,
          subtitle: AppTexts.linkSaveSubtitle,
          trailing: _Chevron(),
        ),
      ),
    );
  }
}

/// Pengganti baris "Simpan tautan" saat batas tautan tercapai.
class _LinkLimitRow extends StatelessWidget {
  const _LinkLimitRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: _RowContent(
        icon: RbIcons.noteLink,
        title: AppTexts.linkSaveTitle,
        subtitle: AppTexts.linkLimitReached(AppConstants.linksPerItem),
        enabled: false,
      ),
    );
  }
}

/// Satu tautan di sheet: ketuk membuka dialog, menu titik tiga menghapus.
class _LinkRow extends ConsumerWidget {
  const _LinkRow({
    super.key,
    required this.description,
    required this.url,
    required this.onRemove,
  });

  final String description;
  final String url;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final String shown = AttachmentLabels.linkDisplay(url);

    return InkWell(
      onTap: () =>
          showLinkOpenDialog(context, url: url, description: description),
      child: _RowContent(
        semanticsLabel: AppTexts.linkRowLabel(description, shown),
        icon: RbIcons.noteLink,
        title: description,
        subtitle: shown,
        trailing: PopupMenuButton<String>(
          popUpAnimationStyle: appMenuMotion(context),
          shape: const RoundedRectangleBorder(borderRadius: RbRadius.card),
          tooltip: AppTexts.linkMenu,
          icon: Icon(RbIcons.more, color: colors.primary),
          constraints: const BoxConstraints(minWidth: RbSize.touchTarget),
          onSelected: (_) => onRemove(),
          itemBuilder: (_) => const <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'delete',
              child: Text(AppTexts.linkDelete),
            ),
          ],
        ),
      ),
    );
  }
}
