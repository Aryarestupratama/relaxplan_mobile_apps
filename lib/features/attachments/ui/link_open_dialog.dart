import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/state/link_opener.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';

/// Dialog "Buka tautan?" (mockup tautan). Tautan hanya dibuka setelah
/// pengguna menekan "Buka"; hanya http dan https (OQ-P81).
Future<void> showLinkOpenDialog(
  BuildContext context, {
  required String url,
  required String description,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _LinkOpenDialog(url: url, description: description),
  );
}

class _LinkOpenDialog extends ConsumerStatefulWidget {
  const _LinkOpenDialog({required this.url, required this.description});

  final String url;
  final String description;

  @override
  ConsumerState<_LinkOpenDialog> createState() => _LinkOpenDialogState();
}

class _LinkOpenDialogState extends ConsumerState<_LinkOpenDialog> {
  bool _opening = false;
  bool _failed = false;
  bool _copied = false;

  Future<void> _open() async {
    if (_opening) {
      return;
    }
    setState(() {
      _opening = true;
      _failed = false;
      _copied = false;
    });
    bool ok = false;
    try {
      final Uri? uri = Uri.tryParse(widget.url);
      if (uri != null) {
        ok = await ref.read(linkOpenerProvider).open(uri);
      }
    } on Object {
      ok = false;
    }
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _opening = false;
      _failed = true;
    });
  }

  /// Atas ketukan pengguna saja (RULE-P031: tidak ada salin otomatis).
  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.url));
    if (mounted) {
      setState(() => _copied = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Dialog(
      key: const Key('link_open_dialog'),
      backgroundColor: colors.card,
      insetPadding: EdgeInsets.all(space.screenPadding),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: RbSize.touchTarget,
                  height: RbSize.touchTarget,
                  child: Icon(RbIcons.externalLink, color: colors.primary),
                ),
              ),
            ),
            SizedBox(height: space.md),
            Semantics(
              header: true,
              child: Text(AppTexts.linkOpenTitle, style: text.h3),
            ),
            SizedBox(height: space.xs),
            Text(AppTexts.linkOpenBody, style: text.small),
            SizedBox(height: space.md),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.softLavender,
                borderRadius: RbRadius.input,
              ),
              child: Padding(
                padding: EdgeInsets.all(space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(widget.description, style: text.button),
                    SizedBox(height: space.xs),
                    Text(
                      AttachmentLabels.linkDisplay(widget.url),
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            if (_failed)
              Semantics(
                liveRegion: true,
                container: true,
                child: Padding(
                  key: const Key('link_open_failed'),
                  padding: EdgeInsets.only(top: space.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _copied
                            ? AppTexts.linkCopied
                            : AppTexts.linkOpenFailed,
                        style: text.small,
                      ),
                      TextButton(
                        key: const Key('link_open_copy'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            RbSize.touchTarget,
                            RbSize.touchTarget,
                          ),
                        ),
                        onPressed: _copy,
                        child: const Text(AppTexts.linkCopy),
                      ),
                    ],
                  ),
                ),
              ),
            SizedBox(height: space.md),
            FilledButton(
              key: const Key('link_open_confirm'),
              onPressed: _opening ? null : _open,
              child: const Text(AppTexts.linkOpenAction),
            ),
            TextButton(
              key: const Key('link_open_cancel'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(RbSize.touchTarget),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppTexts.linkCancel),
            ),
          ],
        ),
      ),
    );
  }
}
