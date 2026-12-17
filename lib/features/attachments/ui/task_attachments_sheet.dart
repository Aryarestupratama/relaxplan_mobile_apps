import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_picker.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Membuka sheet Lampiran (mockup P101) di atas formulir tugas.
///
/// [existing] adalah lampiran yang sudah tersimpan (kosong untuk tugas
/// baru); [selection] adalah isian sheet ini sebelumnya. Mengembalikan null
/// bila ditutup tanpa perubahan; panah kembali dan "Selesai" sama-sama
/// mengembalikan isian terakhir.
Future<AttachmentSelection?> showTaskAttachmentsSheet(
  BuildContext context, {
  required List<Attachment> existing,
  required AttachmentSelection selection,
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
    builder: (_) =>
        _TaskAttachmentsSheet(existing: existing, selection: selection),
  );
}

class _TaskAttachmentsSheet extends ConsumerStatefulWidget {
  const _TaskAttachmentsSheet({
    required this.existing,
    required this.selection,
  });

  final List<Attachment> existing;
  final AttachmentSelection selection;

  @override
  ConsumerState<_TaskAttachmentsSheet> createState() =>
      _TaskAttachmentsSheetState();
}

class _TaskAttachmentsSheetState extends ConsumerState<_TaskAttachmentsSheet> {
  late List<StagedAttachment> _staged;
  late Set<String> _removed;
  AttachmentProblem? _problem;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _staged = List<StagedAttachment>.of(widget.selection.staged);
    _removed = Set<String>.of(widget.selection.removedIds);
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
    Navigator.of(
      context,
    ).pop(AttachmentSelection(staged: _staged, removedIds: _removed));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool full = _count >= AppConstants.attachmentsPerItem;
    final AttachmentProblem? problem = _problem;
    final List<Attachment> kept = _keptExisting;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(left: space.sm, right: space.screenPadding),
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
                  Text(AppTexts.attachmentsHintTask, style: text.small),
                  SizedBox(height: space.md),
                  SurfaceCard(
                    key: const Key('task_attachments_zone'),
                    color: colors.softLavender,
                    onTap: (full || _picking) ? null : _pick,
                    child: Semantics(
                      button: true,
                      enabled: !full && !_picking,
                      label: AppTexts.attachmentsPickZone,
                      excludeSemantics: true,
                      child: Column(
                        children: <Widget>[
                          Icon(RbIcons.upload, color: colors.primary),
                          SizedBox(height: space.xs),
                          Text(
                            AppTexts.attachmentsPickZone,
                            style: text.button,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: space.xs),
                          Text(
                            AppTexts.attachmentsPickHint(
                              AttachmentLabels.maxMb,
                            ),
                            style: text.caption,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: space.md),
                  OutlinedButton.icon(
                    key: const Key('task_attachments_pick_file'),
                    onPressed: (full || _picking) ? null : _pick,
                    icon: const Icon(RbIcons.folder),
                    label: const Text(AppTexts.attachmentsPickFile),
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
                    SizedBox(height: space.lg),
                    Semantics(
                      header: true,
                      child: Text(
                        AppTexts.attachmentsListTitle(_count),
                        style: text.h3,
                      ),
                    ),
                    SizedBox(height: space.sm),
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
                  SizedBox(height: space.lg),
                  FilledButton(
                    key: const Key('task_attachments_done'),
                    onPressed: _finish,
                    child: const Text(AppTexts.attachmentsDone),
                  ),
                ],
              ),
            ),
          ),
        ],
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
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.only(bottom: space.sm),
      child: SurfaceCard(
        padding: EdgeInsets.only(
          left: space.md,
          top: space.xs,
          bottom: space.xs,
          right: space.xs,
        ),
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
                    name,
                    style: text.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    AttachmentLabels.size(sizeBytes),
                    style: text.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppTexts.attachmentsRemove(name),
              constraints: const BoxConstraints(
                minWidth: RbSize.touchTarget,
                minHeight: RbSize.touchTarget,
              ),
              onPressed: onRemove,
              icon: Icon(RbIcons.close, color: colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
