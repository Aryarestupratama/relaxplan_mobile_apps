import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Keadaan kosong "Tugas hari ini" (SCR-P09, mockup 9): ikon tambah dalam
/// lingkaran, pesan hangat, "Tambah tugas", dan "Bagi dengan AI".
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

    return Container(
      padding: EdgeInsets.all(space.lg),
      decoration: BoxDecoration(
        color: colors.softLavender,
        borderRadius: RbRadius.panel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(height: space.lg),
          Center(
            child: ExcludeSemantics(
              child: Container(
                width: RbSize.setupIconCircle,
                height: RbSize.setupIconCircle,
                decoration: BoxDecoration(
                  color: colors.card,
                  shape: BoxShape.circle,
                ),
                child: Icon(RbIcons.homeEmpty, color: colors.primary),
              ),
            ),
          ),
          SizedBox(height: space.md),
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
          SizedBox(height: space.lg),
          TapShrink(
            child: FilledButton(
              key: const Key('home_empty_add_button'),
              onPressed: onAddTask,
              child: const Text(AppTexts.addTask),
            ),
          ),
          SizedBox(height: space.sm),
          TextButton(
            key: const Key('home_empty_ai_button'),
            onPressed: onSplit,
            child: const Text(AppTexts.splitTitle),
          ),
        ],
      ),
    );
  }
}
