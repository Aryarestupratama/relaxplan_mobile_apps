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
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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
  bool _menuOpen = false;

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
    setState(() {
      // Gambar yang tadinya gagal dimuat kini punya berkas lokal.
      if (attachment.mime.startsWith('image/')) {
        _image ??= file;
      }
      _phase = opened ? _Phase.idle : _Phase.noApp;
    });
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
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text(AppTexts.errorGeneric)));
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
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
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
                    style: text.body.copyWith(fontWeight: FontWeight.w700),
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
              popUpAnimationStyle: appMenuMotion(context),
              key: const Key('attachment_viewer_menu'),
              tooltip: AppTexts.viewerMenu,
              position: PopupMenuPosition.under,
              color: colors.card,
              shape: const RoundedRectangleBorder(borderRadius: RbRadius.group),
              icon: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _menuOpen ? colors.tint : null,
                ),
                child: SizedBox.square(
                  dimension: RbSize.circleButton,
                  child: Icon(RbIcons.more, color: colors.primary),
                ),
              ),
              onOpened: () => setState(() => _menuOpen = true),
              onCanceled: () => setState(() => _menuOpen = false),
              onSelected: (_Menu item) {
                setState(() => _menuOpen = false);
                switch (item) {
                  case _Menu.download:
                    unawaited(_download(attachment));
                  case _Menu.openExternal:
                    unawaited(_openExternal(attachment));
                  case _Menu.detach:
                    unawaited(_detach(attachment));
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<_Menu>>[
                _menuItem(
                  const Key('attachment_menu_download'),
                  _Menu.download,
                  RbIcons.download,
                  AppTexts.viewerDownload,
                ),
                _menuItem(
                  const Key('attachment_menu_open_external'),
                  _Menu.openExternal,
                  RbIcons.externalLink,
                  AppTexts.viewerOpenExternal,
                ),
                PopupMenuDivider(
                  height: RbSize.borderWidth,
                  color: colors.hairline,
                ),
                _menuItem(
                  const Key('attachment_menu_detach'),
                  _Menu.detach,
                  RbIcons.unlink,
                  AppTexts.viewerDetach,
                  color: colors.danger,
                ),
              ],
            ),
        ],
      ),
      // Bar fokus hanya pada pratinjau (gambar, PDF); tidak saat memuat atau
      // gagal (mockup).
      bottomNavigationBar:
          focusTask == null ||
              !(isImage || attachment?.mime == 'application/pdf') ||
              _phase == _Phase.opening ||
              _phase == _Phase.failed
          ? null
          : Material(
              color: colors.card,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: space.screenPadding,
                    vertical: space.sm,
                  ),
                  child: TapShrink(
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
              ),
            ),
      body: attachment == null
          ? Center(
              child: Text(
                async.isLoading ? '' : AppTexts.viewerGone,
                style: text.body,
              ),
            )
          : ColoredBox(
              color: colors.surfaceAlt,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  _body(attachment, isImage),
                  if (_phase == _Phase.opening)
                    Align(
                      alignment: Alignment.topCenter,
                      child: LinearProgressIndicator(
                        key: const Key('attachment_viewer_progress'),
                        minHeight: RbSize.borderWidthSelected,
                        color: colors.primary,
                        backgroundColor: colors.hairline,
                      ),
                    ),
                  if (_menuOpen)
                    ColoredBox(color: colors.primary.withValues(alpha: 0.28)),
                ],
              ),
            ),
    );
  }

  Widget _body(Attachment attachment, bool isImage) {
    if (_phase == _Phase.failed) {
      return _Notice(
        onOpen: () => _openExternal(attachment),
        onRetry: isImage && _image == null
            ? _loadImage
            : () => _retry(attachment),
      );
    }
    if (isImage) {
      final File? image = _image;
      return image == null
          ? const _Loading()
          : _ImageBody(
              file: image,
              onRetry: _loadImage,
              onOpen: () => _openExternal(attachment),
            );
    }
    if (_phase == _Phase.opening) {
      return const _Loading();
    }
    return _FileBody(
      attachment: attachment,
      phase: _phase,
      onOpen: () => _openExternal(attachment),
      onDownload: () => _download(attachment),
    );
  }

  PopupMenuItem<_Menu> _menuItem(
    Key key,
    _Menu value,
    IconData icon,
    String label, {
    Color? color,
  }) {
    return PopupMenuItem<_Menu>(
      key: key,
      value: value,
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            size: RbSize.iconSmall,
            color: color ?? context.rbColors.primary,
          ),
          SizedBox(width: context.rbSpace.sm),
          Flexible(
            child: Text(
              label,
              style: context.rbText.small.copyWith(
                color: color ?? context.rbColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Memuat: kerangka halaman di kartu putih dengan keterangan di bawahnya.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    Widget bar(double width, [double height = 8]) => Padding(
      padding: EdgeInsets.only(bottom: space.sm),
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: width,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: colors.surfaceAlt,
            borderRadius: RbRadius.input,
          ),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.all(space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ExcludeSemantics(
              child: Container(
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: RbRadius.group,
                ),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.all(space.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      bar(0.65, 12),
                      SizedBox(height: space.sm),
                      bar(1),
                      bar(0.92),
                      bar(0.8),
                      SizedBox(height: space.sm),
                      bar(1, 96),
                      SizedBox(height: space.sm),
                      bar(1),
                      bar(0.84),
                      bar(0.75),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: space.md),
          Text(
            AppTexts.viewerOpening,
            style: context.rbText.small,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Kartu putih di tengah layar untuk berkas dan kegagalan.
class _CenterCard extends StatelessWidget {
  const _CenterCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.md),
        child: Container(
          padding: EdgeInsets.all(space.lg),
          decoration: BoxDecoration(
            color: context.rbColors.card,
            borderRadius: RbRadius.group,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _ImageBody extends StatelessWidget {
  const _ImageBody({
    required this.file,
    required this.onRetry,
    required this.onOpen,
  });

  final File file;
  final VoidCallback onRetry;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    // Gulir dan cubit untuk memperbesar (mockup: zoom cubit).
    return Padding(
      padding: EdgeInsets.all(context.rbSpace.md),
      child: Material(
        color: context.rbColors.card,
        borderRadius: RbRadius.group,
        clipBehavior: Clip.antiAlias,
        child: InteractiveViewer(
          key: const Key('attachment_viewer_image'),
          maxScale: 5,
          child: Center(
            child: Image.file(
              file,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) =>
                  _Notice(onRetry: onRetry, onOpen: onOpen),
            ),
          ),
        ),
      ),
    );
  }
}

/// Varian "tidak dapat dipratinjau", di tengah layar.
class _FileBody extends StatelessWidget {
  const _FileBody({
    required this.attachment,
    required this.phase,
    required this.onOpen,
    required this.onDownload,
  });

  final Attachment attachment;
  final _Phase phase;
  final VoidCallback onOpen;
  final VoidCallback onDownload;

  IconData get _icon {
    final String mime = attachment.mime;
    if (mime.contains('spreadsheet') || mime.contains('ms-excel')) {
      return RbIcons.fileSheet;
    }
    return RbIcons.file;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return _CenterCard(
      children: <Widget>[
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: RbRadius.card,
            ),
            child: SizedBox.square(
              dimension: RbSize.touchTarget,
              child: Icon(_icon, color: colors.primary),
            ),
          ),
        ),
        SizedBox(height: space.md),
        Text(
          attachment.originalName,
          style: text.body.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: space.xs),
        Text(
          AttachmentLabels.size(attachment.sizeBytes),
          style: text.caption,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: space.lg),
        TapShrink(
          child: FilledButton(
            key: const Key('attachment_viewer_open_button'),
            onPressed: onOpen,
            child: const Text(AppTexts.viewerOpenExternal),
          ),
        ),
        SizedBox(height: space.xs),
        TextButton(
          key: const Key('attachment_viewer_download_button'),
          onPressed: onDownload,
          child: const Text(AppTexts.viewerDownload),
        ),
        if (phase == _Phase.noApp)
          Padding(
            padding: EdgeInsets.only(top: space.md),
            child: Text(
              AppTexts.viewerNoApp,
              key: const Key('attachment_viewer_notice'),
              style: text.small.copyWith(color: colors.warning),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

/// Gagal: ikon peringatan, pesan, "Coba lagi", dan buka dengan aplikasi lain.
class _Notice extends StatelessWidget {
  const _Notice({required this.onRetry, required this.onOpen});

  final VoidCallback onRetry;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      liveRegion: true,
      container: true,
      child: _CenterCard(
        key: const Key('attachment_viewer_notice'),
        children: <Widget>[
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.softPeach,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: RbSize.touchTarget,
                child: Icon(RbIcons.errorCircle, color: colors.warning),
              ),
            ),
          ),
          SizedBox(height: space.md),
          Text(
            AppTexts.viewerFailed,
            style: text.body.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: space.xs),
          Text(
            AppTexts.viewerFailedHint,
            style: text.caption,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: space.lg),
          TapShrink(
            child: FilledButton(
              key: const Key('attachment_viewer_retry'),
              onPressed: onRetry,
              child: const Text(AppTexts.viewerRetry),
            ),
          ),
          SizedBox(height: space.xs),
          TextButton(
            key: const Key('attachment_viewer_open_button'),
            onPressed: onOpen,
            child: const Text(AppTexts.viewerOpenExternal),
          ),
        ],
      ),
    );
  }
}
