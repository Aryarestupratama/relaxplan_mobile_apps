import 'package:flutter/material.dart';

/// Mematikan transisi antarlayar bila pengguna meminta pengurangan gerak
/// (`MediaQuery.disableAnimations`; RULE-P055, Design bagian 9). Bila tidak
/// diminta, [child] dikembalikan apa adanya. Dipasang di atas Navigator.
class ReducedMotionScope extends StatelessWidget {
  const ReducedMotionScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final ThemeData theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        pageTransitionsTheme: PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            for (final TargetPlatform platform in TargetPlatform.values)
              platform: const _InstantPageTransitionsBuilder(),
          },
        ),
      ),
      child: child,
    );
  }
}

/// Layar baru langsung tampil tanpa geser atau pudar.
class _InstantPageTransitionsBuilder extends PageTransitionsBuilder {
  const _InstantPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
