import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Keadaan kosong Beranda (SCR-P09, mockup 9): lingkaran ilustrasi lavender,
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
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: space.lg),
        ExcludeSemantics(
          child: Center(
            child: Container(
              width: RbSize.homeEmptyIconCircle,
              height: RbSize.homeEmptyIconCircle,
              decoration: BoxDecoration(
                color: colors.softLavender,
                shape: BoxShape.circle,
              ),
              child: Icon(
                RbIcons.bookOpen,
                size: RbSize.homeEmptyIcon,
                color: colors.primary,
              ),
            ),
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
