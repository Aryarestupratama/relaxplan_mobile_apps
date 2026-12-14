import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_sheet.dart';

/// Tombol di bar atas Jadwal yang membuka "Pilih tampilan" (SCR-P26).
class ViewPickerButton extends StatelessWidget {
  const ViewPickerButton({super.key, required this.current});

  /// Tampilan yang sedang aktif.
  final ScheduleView current;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('view_picker_button'),
      tooltip: AppTexts.viewPickerOpen,
      constraints: const BoxConstraints(
        minWidth: RbSize.touchTarget,
        minHeight: RbSize.touchTarget,
      ),
      onPressed: () => unawaited(showViewPicker(context, current: current)),
      // Lingkaran abu muda (mockup 13); area sentuh tetap 48dp.
      icon: Container(
        width: RbSize.circleButton,
        height: RbSize.circleButton,
        decoration: BoxDecoration(
          color: context.rbColors.surfaceAlt,
          shape: BoxShape.circle,
        ),
        child: const Icon(RbIcons.viewPicker),
      ),
    );
  }
}
