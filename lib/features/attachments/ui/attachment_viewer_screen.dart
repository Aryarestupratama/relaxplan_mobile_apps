import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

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
import 'package:relaxplan/features/attachments/state/attachment_providers.dart';
import 'package:relaxplan/features/attachments/state/attachment_saver.dart';
import 'package:relaxplan/features/attachments/state/attachment_view_providers.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

enum _Menu { download, openExternal, detach }

enum _Phase { idle, opening, failed, noApp }

/// Penampil Dokumen (mockup P101b). Gambar tampil di dalam aplikasi dengan
/// zoom cubit; PDF, Excel, dan Word memakai varian "tidak dapat
/// dipratinjau" dan dibuka dengan aplikasi lain (OQ-P84). Unduh, Bagikan,
/// dan Salin tautan tidak dibangun (RULE-P031; OQ-P86).
class AttachmentViewerScreen extends ConsumerStatefulWidget {
  const AttachmentViewerScreen({super.key, required this.attachmentId});

  final String attachmentId;

  @override
  ConsumerState<AttachmentViewerScreen> createState() =>
      _AttachmentViewerScreenState();
}

class _AttachmentViewerScreenState
    extends ConsumerState<AttachmentViewerScreen> {
  _Phase _phase = _Phase.idle;

  /// Aksi terakhir yang gagal, untuk "Coba lagi".
  _Menu _lastAction = _Menu.openExternal;
  File? _image;
  bool _imageRequested = false;

  /// Mengunduh bila perlu lalu mengembalikan berkas lokal; null bila gagal.
  Future<File?> _fetch() async {
    try {
      return await ref
          .read(attachmentRepositoryProvider)
          .openFile(widget.attachmentId);
    } on Object {
      return null;
    }
  }

  Future<void> _loadImage() async {
    setState(() => _phase = _Phase.opening);
    final File? file = await _fetch();
    if (!mounted) {
      return;
    }
    setState(() {
      _image = file;
      _phase = file == null ? _Phase.failed : _Phase.idle;
    });
  }

  /// Unduh: menyimpan satu berkas ke lokasi pilihan pengguna lewat dialog
  /// simpan sistem. Dibatalkan = tanpa pesan.
  Future<void> _download(Attachment attachment) async {
    if (_phase == _Phase.opening) {
      return;
    }
    _lastAction = _Menu.download;
    setState(() => _phase = _Phase.opening);
    final File? file = await _fetch();
    if (!mounted) {
      return;
    }
    if (file == null) {
      setState(() => _phase = _Phase.failed);
      return;
    }
    String? saved;
    try {
      final Uint8List bytes = await file.readAsBytes();
      saved = await ref
          .read(attachmentSaverProvider)
          .save(attachment.originalName, bytes);
    } on Object {
      if (mounted) {
        setState(() => _phase = _Phase.failed);
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _phase = _Phase.idle);
    if (saved != null) {
      Snack.show(context, AppTexts.viewerSaved);
    }
  }

  void _retry(Attachment attachment) {
    switch (_lastAction) {
      case _Menu.download:
        unawaited(_download(attachment));
      case _Menu.openExternal:
      case _Menu.detach:
        unawaited(_openExternal(attachment));
    }
  }

  Future<void> _openExternal(Attachment attachment) async {
    if (_phase == _Phase.opening) {
      return;
    }
    _lastAction = _Menu.openExternal;
    setState(() => _phase = _Phase.opening);
    final File? file = await _fetch();
    if (!mounted) {
      return;
    }
    if (file == null) {
      setState(() => _phase = _Phase.failed);
      return;
    }
    bool opened;
    try {
      opened = await ref
          .read(attachmentOpenerProvider)
          .open(file.path, attachment.mime);
    } on Object {
      opened = false;
    }
    if (!mounted) {
      return;
    }
    setState(() => _phase = opened ? _Phase.idle : _Phase.noApp);
  }

  Future<void> _detach(Attachment attachment) async {
    final bool ok = await AppConfirmDialog.show(
      context,
      title: AppTexts.detachTitle,
      message: AppTexts.detachMessage,
      confirmLabel: AppTexts.detachConfirm,
      destructive: true,
    );
    if (!ok || !mounted) {
      return;
    }
    try {
      await ref.read(attachmentRepositoryProvider).remove(attachment.id);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppTexts.errorGeneric)));
      }
      return;
    }
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final AsyncValue<Attachment?> async = ref.watch(
      attachmentByIdProvider(widget.attachmentId),
    );
    final Attachment? attachment = async.value;
    final String? taskTitle = attachment == null
        ? null
        : (attachment.ownerType == AttachmentOwner.task
              ? ref.watch(taskByIdProvider(attachment.ownerId)).value?.title
              : ref.watch(noteByIdProvider(attachment.ownerId)).value?.topic);

    // "Mulai fokus": tugas pemilik lampiran, atau tugas yang terhubung ke
    // catatan pemiliknya (P102). Tanpa tugas, bar bawah disembunyikan.
    final String? focusTaskId = attachment == null
        ? null
        : (attachment.ownerType == AttachmentOwner.task
              ? attachment.ownerId
              : ref.watch(noteByIdProvider(attachment.ownerId)).value?.taskId);
    final Task? focusTask = focusTaskId == null
        ? null
        : ref.watch(taskByIdProvider(focusTaskId)).value;

    final bool isImage = attachment?.mime.startsWith('image/') ?? false;
    if (attachment != null && isImage && !_imageRequested) {
      _imageRequested = true;
      unawaited(Future<void>.microtask(_loadImage));
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppTexts.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(RbIcons.back, color: colors.primary),
        ),
        titleSpacing: 0,
        title: attachment == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    attachment.originalName,
                    style: text.h3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    AppTexts.viewerSubtitle(taskTitle),
                    style: text.caption.copyWith(color: colors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
        actions: <Widget>[
          if (attachment != null)
            PopupMenuButton<_Menu>(
              key: const Key('attachment_viewer_menu'),
              tooltip: AppTexts.viewerMenu,
              icon: Icon(RbIcons.more, color: colors.primary),
              onSelected: (_Menu item) {
                switch (item) {
                  case _Menu.download:
                    unawaited(_download(attachment));
                  case _Menu.openExternal:
                    unawaited(_openExternal(attachment));
                  case _Menu.detach:
                    unawaited(_detach(attachment));
                }
              },
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<_Menu>>[
                    PopupMenuItem<_Menu>(
                      key: const Key('attachment_menu_download'),
                      value: _Menu.download,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            RbIcons.download,
                            size: RbSize.iconSmall,
                            color: colors.primary,
                          ),
                          SizedBox(width: space.sm),
                          const Flexible(child: Text(AppTexts.viewerDownload)),
                        ],
                      ),
                    ),
                    PopupMenuItem<_Menu>(
                      key: const Key('attachment_menu_open_external'),
                      value: _Menu.openExternal,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            RbIcons.externalLink,
                            size: RbSize.iconSmall,
                            color: colors.primary,
                          ),
                          SizedBox(width: space.sm),
                          const Flexible(
                            child: Text(AppTexts.viewerOpenExternal),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem<_Menu>(
                      key: const Key('attachment_menu_detach'),
                      value: _Menu.detach,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            RbIcons.unlink,
                            size: RbSize.iconSmall,
                            color: colors.primary,
                          ),
                          SizedBox(width: space.sm),
                          const Flexible(child: Text(AppTexts.viewerDetach)),
                        ],
                      ),
                    ),
                  ],
            ),
        ],
      ),
      bottomNavigationBar: focusTask == null
          ? null
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.all(space.screenPadding),
                child: FilledButton.icon(
                  key: const Key('attachment_viewer_focus_button'),
                  onPressed: () => unawaited(
                    context.push(AppRoutes.focusPath(taskId: focusTask.id)),
                  ),
                  icon: const Icon(RbIcons.play),
                  label: const Text(AppTexts.focusStart),
                ),
              ),
            ),
      body: attachment == null
          ? Center(
              child: Text(
                async.isLoading ? '' : AppTexts.viewerGone,
                style: text.body,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_phase == _Phase.opening)
                  const LinearProgressIndicator(
                    key: Key('attachment_viewer_progress'),
                  ),
                Expanded(
                  child: isImage
                      ? _ImageBody(
                          file: _image,
                          phase: _phase,
                          onRetry: _loadImage,
                        )
                      : _FileBody(
                          attachment: attachment,
                          phase: _phase,
                          onOpen: () => _openExternal(attachment),
                          onDownload: () => _download(attachment),
                          onRetry: () => _retry(attachment),
                        ),
                ),
              ],
            ),
    );
  }
}

class _ImageBody extends StatelessWidget {
  const _ImageBody({
    required this.file,
    required this.phase,
    required this.onRetry,
  });

  final File? file;
  final _Phase phase;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final File? image = file;
    if (image != null) {
      // Gulir dan cubit untuk memperbesar (mockup: zoom cubit).
      return InteractiveViewer(
        key: const Key('attachment_viewer_image'),
        maxScale: 5,
        child: Center(
          child: Image.file(
            image,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) =>
                _Notice(phase: _Phase.failed, onRetry: onRetry),
          ),
        ),
      );
    }
    if (phase == _Phase.opening) {
      return Center(
        child: Text(AppTexts.viewerOpening, style: context.rbText.small),
      );
    }
    return _Notice(phase: _Phase.failed, onRetry: onRetry);
  }
}

class _FileBody extends StatelessWidget {
  const _FileBody({
    required this.attachment,
    required this.phase,
    required this.onOpen,
    required this.onDownload,
    required this.onRetry,
  });

  final Attachment attachment;
  final _Phase phase;
  final VoidCallback onOpen;
  final VoidCallback onDownload;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SingleChildScrollView(
      padding: EdgeInsets.all(space.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(height: space.xl),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.softLavender,
                borderRadius: RbRadius.bubble,
              ),
              child: SizedBox(
                width: RbSize.illustration,
                height: RbSize.illustration,
                child: Icon(RbIcons.file, size: RbSize.icon, color: colors.primary),
              ),
            ),
          ),
          SizedBox(height: space.md),
          Text(
            attachment.originalName,
            style: text.h3,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: space.xs),
          Text(
            AttachmentLabels.size(attachment.sizeBytes),
            style: text.small,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: space.lg),
          FilledButton(
            key: const Key('attachment_viewer_open_button'),
            onPressed: phase == _Phase.opening ? null : onOpen,
            child: const Text(AppTexts.viewerOpenExternal),
          ),
          SizedBox(height: space.xs),
          TextButton(
            key: const Key('attachment_viewer_download_button'),
            onPressed: phase == _Phase.opening ? null : onDownload,
            child: const Text(AppTexts.viewerDownload),
          ),
          if (phase == _Phase.opening)
            Padding(
              padding: EdgeInsets.only(top: space.md),
              child: Text(
                AppTexts.viewerOpening,
                style: text.small,
                textAlign: TextAlign.center,
              ),
            ),
          if (phase == _Phase.failed || phase == _Phase.noApp)
            Padding(
              padding: EdgeInsets.only(top: space.md),
              child: _Notice(phase: phase, onRetry: onRetry),
            ),
        ],
      ),
    );
  }
}

/// Pesan gagal berikon peringatan dengan "Coba lagi" (mockup varian 3).
class _Notice extends StatelessWidget {
  const _Notice({required this.phase, required this.onRetry});

  final _Phase phase;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String message = phase == _Phase.noApp
        ? AppTexts.viewerNoApp
        : AppTexts.viewerFailed;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        key: const Key('attachment_viewer_notice'),
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                RbIcons.errorField,
                size: RbSize.iconSmall,
                color: colors.warning,
              ),
              SizedBox(width: space.xs),
              Flexible(
                child: Text(
                  message,
                  style: text.small.copyWith(color: colors.warning),
                ),
              ),
            ],
          ),
          if (phase == _Phase.failed)
            TextButton(
              key: const Key('attachment_viewer_retry'),
              onPressed: onRetry,
              child: const Text(AppTexts.viewerRetry),
            ),
        ],
      ),
    );
  }
}
