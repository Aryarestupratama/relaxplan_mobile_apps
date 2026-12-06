import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Pratinjau token dan komponen dasar. Hanya tampil di flavor dev dan
/// dihapus saat Beranda dibangun (TASK-P034). Ikon sementara memakai ikon
/// Material; Lucide dipasang pada layar nyata pertama (TASK-P032).
class DesignPreviewSection extends StatelessWidget {
  const DesignPreviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final colors = context.rbColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(AppTexts.previewTitle, style: context.rbText.h2),
        SizedBox(height: space.lg),
        Wrap(
          spacing: space.sm,
          runSpacing: space.sm,
          children: <Widget>[
            FilledButton(
              onPressed: () {},
              child: const Text(AppTexts.previewPrimary),
            ),
            OutlinedButton(
              onPressed: () {},
              child: const Text(AppTexts.previewSecondary),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(AppTexts.previewGhost),
            ),
            const FilledButton(
              onPressed: null,
              child: Text(AppTexts.previewPrimary),
            ),
          ],
        ),
        SizedBox(height: space.sectionGap),
        const SurfaceCard(child: Text(AppTexts.previewCardBody)),
        SizedBox(height: space.cardGap),
        SurfaceCard(
          color: colors.softLavender,
          child: const Text(AppTexts.previewCardBody),
        ),
        SizedBox(height: space.sectionGap),
        ErrorAlert(
          icon: Icons.cloud_off_outlined,
          message: AppTexts.previewErrorMessage,
          onRetry: () {},
        ),
        SizedBox(height: space.sectionGap),
        EmptyState(
          icon: Icons.inbox_outlined,
          title: AppTexts.previewEmptyTitle,
          message: AppTexts.previewEmptyMessage,
          actionLabel: AppTexts.previewEmptyAction,
          onAction: () {},
        ),
        SizedBox(height: space.sectionGap),
        OutlinedButton(
          onPressed: () => Snack.show(context, AppTexts.previewSnackMessage),
          child: const Text(AppTexts.previewShowSnack),
        ),
        SizedBox(height: space.xl),
      ],
    );
  }
}
