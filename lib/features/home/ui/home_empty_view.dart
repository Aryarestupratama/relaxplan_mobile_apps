import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Keadaan kosong Beranda (SCR-P09, mockup 7): panel ilustrasi pastel,
/// pesan hangat, tombol utama "Tambah tugas", dan tombol "Bagi dengan AI".
/// Panel ilustrasi bersifat dekoratif; keterangan placeholder di mockup
/// tidak ditampilkan.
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
        ExcludeSemantics(
          child: Container(
            height: RbSize.homeEmptyPanelHeight,
            decoration: BoxDecoration(
              color: colors.softMint,
              borderRadius: RbRadius.panel,
            ),
            alignment: Alignment.center,
            child: Container(
              width: RbSize.homeEmptyIconCircle,
              height: RbSize.homeEmptyIconCircle,
              decoration: BoxDecoration(
                color: colors.card,
                shape: BoxShape.circle,
              ),
              child: Icon(
                RbIcons.bookOpen,
                size: RbSize.icon,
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
            style: text.h3,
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
        OutlinedButton.icon(
          key: const Key('home_empty_ai_button'),
          onPressed: onSplit,
          icon: const Icon(RbIcons.ai),
          label: const Text(AppTexts.splitTitle),
        ),
      ],
    );
  }
}
