import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ajakan "Bagi dengan AI" di Beranda (CMP-P11, FR-P007).
class AiHintCard extends StatelessWidget {
  const AiHintCard({required this.onAction, super.key});

  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SurfaceCard(
      color: colors.softLavender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  RbIcons.ai,
                  size: RbSize.icon,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(AppTexts.aiHintTitle, style: text.h3),
                    SizedBox(height: space.xs),
                    Text(AppTexts.aiHintMessage, style: text.body),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: space.md),
          OutlinedButton(
            key: const Key('ai_hint_button'),
            onPressed: onAction,
            child: const Text(AppTexts.splitTitle),
          ),
        ],
      ),
    );
  }
}
