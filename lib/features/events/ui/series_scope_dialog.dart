import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Cakupan ubah atau hapus acara berulang ("hanya yang ini" ditunda, TL-P45).
enum SeriesScope { following, all }

/// Null bila dibatalkan. [allowAll] salah bila tanggal dipindah.
/// [followingNote] menjelaskan kemunculan mana yang dimaksud "ini".
Future<SeriesScope?> showSeriesScopeDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String followingNote,
  bool allowAll = true,
  bool destructive = false,
}) {
  return showAppDialog<SeriesScope>(
    context: context,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _SeriesScopeDialog(
      title: title,
      message: message,
      followingNote: followingNote,
      allowAll: allowAll,
      destructive: destructive,
    ),
  );
}

class _SeriesScopeDialog extends StatefulWidget {
  const _SeriesScopeDialog({
    required this.title,
    required this.message,
    required this.followingNote,
    required this.allowAll,
    required this.destructive,
  });

  final String title;
  final String message;
  final String followingNote;
  final bool allowAll;
  final bool destructive;

  @override
  State<_SeriesScopeDialog> createState() => _SeriesScopeDialogState();
}

class _SeriesScopeDialogState extends State<_SeriesScopeDialog> {
  late SeriesScope _scope = widget.allowAll
      ? SeriesScope.all
      : SeriesScope.following;

  Widget _option(SeriesScope scope, String label, {String? note}) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool selected = scope == _scope;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.soft : colors.surfaceAlt,
        child: InkWell(
          key: Key('series_scope_${scope.name}'),
          onTap: () => setState(() => _scope = scope),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          label,
                          style: text.small.copyWith(color: colors.text),
                        ),
                        if (note != null) Text(note, style: text.caption),
                      ],
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Container(
                    width: RbSize.iconSmall,
                    height: RbSize.iconSmall,
                    decoration: BoxDecoration(
                      color: colors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? colors.primary : colors.inputBorder,
                        width: selected ? 6 : RbSize.borderWidth,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Dialog(
      backgroundColor: colors.card,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.bubble),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(widget.title, style: context.rbText.h3),
            ),
            SizedBox(height: space.sm),
            Text(widget.message, style: context.rbText.small),
            SizedBox(height: space.md),
            ClipRRect(
              borderRadius: RbRadius.card,
              child: Column(
                children: <Widget>[
                  if (widget.allowAll) ...<Widget>[
                    _option(SeriesScope.all, AppTexts.seriesAll),
                    Divider(height: 1, thickness: 1, color: colors.border),
                  ],
                  _option(
                    SeriesScope.following,
                    AppTexts.seriesFollowing,
                    note: widget.followingNote,
                  ),
                ],
              ),
            ),
            SizedBox(height: space.lg),
            TapShrink(
              child: FilledButton(
                key: const Key('series_scope_continue'),
                style: widget.destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: colors.danger,
                        foregroundColor: colors.onPrimary,
                      )
                    : null,
                onPressed: () => Navigator.of(context).pop(_scope),
                child: Text(
                  widget.destructive
                      ? AppTexts.delete
                      : AppTexts.repeatScopeContinue,
                ),
              ),
            ),
            SizedBox(height: space.xs),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppTexts.cancel),
            ),
          ],
        ),
      ),
    );
  }
}
