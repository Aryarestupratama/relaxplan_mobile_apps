import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kepala "Opsi lanjutan" yang membuka dan menutup [child].
class SplitAdvancedSection extends StatelessWidget {
  const SplitAdvancedSection({
    required this.expanded,
    required this.onToggle,
    required this.child,
    super.key,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Divider(height: RbSize.borderWidth, color: colors.hairline),
        Semantics(
          button: true,
          expanded: expanded,
          label:
              '${AppTexts.splitAdvancedTitle}, '
              '${AppTexts.splitAdvancedSubtitle}',
          excludeSemantics: true,
          onTap: onToggle,
          child: InkWell(
            key: const Key('split_advanced_toggle'),
            onTap: onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: space.md),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AppTexts.splitAdvancedTitle,
                            style: text.body.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            AppTexts.splitAdvancedSubtitle,
                            style: text.small.copyWith(color: colors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: space.sm),
                    Icon(
                      expanded ? RbIcons.collapse : RbIcons.expand,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: EdgeInsets.only(top: space.xs),
            child: child,
          ),
      ],
    );
  }
}
