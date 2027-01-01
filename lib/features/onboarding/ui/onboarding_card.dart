import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';

/// Kartu putih berbayang lembut pada ilustrasi Onboarding.
class OnboardingCard extends StatelessWidget {
  const OnboardingCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: RbRadius.card,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(padding: EdgeInsets.all(space.md), child: child),
    );
  }
}
