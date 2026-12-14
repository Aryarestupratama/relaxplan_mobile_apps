import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Baris lipat "Selesai (n)" di bawah daftar Tugas hari ini (mockup B):
/// tertutup menampilkan satu baris dengan panah, terbuka menampilkan
/// [children] (kartu tugas selesai) di bawahnya.
class DoneSection extends StatelessWidget {
  const DoneSection({
    super.key,
    required this.count,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  final int count;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String label = AppTexts.homeDoneSection(count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          button: true,
          expanded: expanded,
          label: label,
          excludeSemantics: true,
          onTap: onToggle,
          child: Material(
            color: colors.surfaceAlt,
            borderRadius: RbRadius.card,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('done_section_toggle'),
              onTap: onToggle,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: space.lg,
                  vertical: space.sm,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        label,
                        style: text.small.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      expanded ? RbIcons.collapse : RbIcons.expand,
                      size: RbSize.icon,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (expanded) ...<Widget>[SizedBox(height: space.cardGap), ...children],
      ],
    );
  }
}
