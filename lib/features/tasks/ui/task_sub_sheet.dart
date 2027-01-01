import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Membuka sub-sheet formulir tugas (Subtugas, Estimasi, Catatan; mockup 10)
/// di atas formulir. Panah kembali dan "Selesai" sama-sama menutupnya.
Future<T?> showTaskSubSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // Pengurangan gerak: sheet langsung tampil (RULE-P055).
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: builder,
  );
}

/// Rangka sub-sheet: bar judul dengan panah kembali, keterangan, isi yang
/// bisa digulir, dan tombol "Selesai" yang menempel di bawah.
class TaskSubSheetScaffold extends StatelessWidget {
  const TaskSubSheetScaffold({
    super.key,
    required this.title,
    this.hint,
    required this.onDone,
    required this.child,
    this.backKey = const Key('task_sub_sheet_back'),
    this.doneKey = const Key('task_sub_sheet_done'),
    this.doneEnabled = true,
    this.secondaryLabel,
    this.onSecondary,
    this.secondaryKey,
    this.footerDivider = false,
  });

  final String title;
  final String? hint;
  final VoidCallback onDone;
  final Widget child;
  final Key backKey;
  final Key doneKey;

  /// Hanya tombol "Selesai"; panah kembali tetap bisa dipakai.
  final bool doneEnabled;

  /// Aksi teks opsional di kiri tombol "Selesai".
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? secondaryKey;

  /// Garis pemisah di atas tombol bawah.
  final bool footerDivider;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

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
                  key: backKey,
                  tooltip: AppTexts.back,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: onDone,
                  icon: Icon(RbIcons.back, color: colors.primary),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: text.h3),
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
                  if (hint case final String note) ...<Widget>[
                    Text(note, style: text.small),
                    SizedBox(height: space.md),
                  ],
                  child,
                ],
              ),
            ),
          ),
          if (footerDivider) ...<Widget>[
            Divider(height: 1, color: colors.hairline),
            SizedBox(height: space.md),
          ],
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              0,
              space.screenPadding,
              space.lg,
            ),
            child: Row(
              children: <Widget>[
                if (secondaryLabel case final String label) ...<Widget>[
                  TextButton(
                    key: secondaryKey,
                    onPressed: onSecondary,
                    child: Text(label),
                  ),
                  SizedBox(width: space.sm),
                ],
                Expanded(
                  child: TapShrink(
                    child: FilledButton(
                      key: doneKey,
                      onPressed: doneEnabled ? onDone : null,
                      child: const Text(AppTexts.subSheetDone),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
