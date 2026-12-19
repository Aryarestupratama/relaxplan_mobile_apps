import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/themed_svg.dart';

/// Keadaan kosong Beranda (SCR-P09, mockup 9): ilustrasi meja belajar (P151),
/// pesan hangat, tombol utama "Tambah tugas", dan tombol teks "Bagi dengan
/// AI". Ilustrasi bersifat dekoratif; keterangan placeholder di mockup tidak
/// ditampilkan.
class HomeEmptyView extends StatelessWidget {
  const HomeEmptyView({
    required this.onAddTask,
    required this.onSplit,
    super.key,
  });

  final VoidCallback onAddTask;
  final VoidCallback onSplit;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: space.lg),
        const Center(
          child: ThemedSvg(
            asset: 'assets/illustrations/meja_belajar.svg',
            width: RbSize.homeEmptyIllustrationWidth,
            height: RbSize.homeEmptyIllustrationHeight,
          ),
        ),
        SizedBox(height: space.xl),
        Semantics(
          header: true,
          child: Text(
            AppTexts.homeEmptyTitle,
            style: text.h2,
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: space.xs),
        Text(
          AppTexts.homeEmptyMessage,
          style: text.small,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: space.xl),
        FilledButton(
          key: const Key('home_empty_add_button'),
          onPressed: onAddTask,
          child: const Text(AppTexts.addTask),
        ),
        SizedBox(height: space.sm),
        TextButton(
          key: const Key('home_empty_ai_button'),
          onPressed: onSplit,
          child: const Text(AppTexts.splitTitle),
        ),
      ],
    );
  }
}
