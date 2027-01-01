import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Sheet bawah (CMP-P08): sudut atas 24, pegangan seret, judul, dan tombol
/// tutup. Isi dapat digulir dan naik mengikuti papan ketik.
abstract final class AppBottomSheet {
  /// Menampilkan sheet berjudul [title] dengan isi dari [builder]. Hasil
  /// berasal dari `Navigator.pop` oleh isi sheet.
  static Future<T?> show<T>(
    BuildContext context, {
    String? title,
    bool showDragHandle = true,
    required WidgetBuilder builder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: showDragHandle,
      clipBehavior: Clip.antiAlias,
      // Pengurangan gerak: sheet langsung tampil (RULE-P055).
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (sheetContext) => _SheetFrame(title: title, builder: builder),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.builder});

  /// Null bila isi sheet membuat kepalanya sendiri.
  final String? title;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title != null)
            Padding(
              padding: EdgeInsets.only(
                left: space.screenPadding,
                right: space.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title!, style: context.rbText.h2),
                    ),
                  ),
                  IconButton(
                    tooltip: AppTexts.close,
                    constraints: const BoxConstraints(
                      minWidth: RbSize.touchTarget,
                      minHeight: RbSize.touchTarget,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(RbIcons.close, color: colors.primary),
                  ),
                ],
              ),
            ),
          Flexible(child: Builder(builder: builder)),
        ],
      ),
    );
  }
}
