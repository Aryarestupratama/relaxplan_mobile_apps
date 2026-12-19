import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';

/// Panel lavender berisi penanda satu slide Onboarding (SCR-P02, mockup
/// Onboarding ulang): lingkaran putih berikon di tengah. Ikon ini
/// **sementara** menggantikan ilustrasi sampai founder memutuskan gambarnya
/// (OQ-P75). Dekoratif, jadi disembunyikan dari pembaca layar.
///
/// TASK-P146: tiap kali slide dibangun (muncul di layar), lingkaran
/// membesar dan memudar masuk. Slide terakhir (`rest`) menambah tiga bintang
/// yang berkedip tanpa henti: loop tak hingga ke-1 yang diizinkan (Design
/// bagian 9, OQ-P144), dibungkus `RepaintBoundary`. Ticker berhenti sendiri
/// saat halaman tidak terlihat (`TickerMode`). Pengurangan gerak: semua
/// langsung tampil diam.
class OnboardingPanel extends StatefulWidget {
  const OnboardingPanel({required this.kind, super.key});

  final OnboardingSlideKind kind;

  @override
  State<OnboardingPanel> createState() => _OnboardingPanelState();
}

class _Star {
  const _Star(this.alignment, this.size, this.phase);

  final Alignment alignment;
  final double size;
  final double phase;
}

class _OnboardingPanelState extends State<OnboardingPanel>
    with TickerProviderStateMixin {
  static const Duration _twinklePeriod = Duration(milliseconds: 2800);
  static const List<_Star> _stars = <_Star>[
    _Star(Alignment(-0.34, -0.38), 14, 0),
    _Star(Alignment(0.40, -0.18), 10, 0.33),
    _Star(Alignment(-0.20, 0.36), 12, 0.66),
  ];

  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: RbMotion.appearLong,
  );
  AnimationController? _twinkle;
  bool _started = false;

  bool get _hasStars => widget.kind == OnboardingSlideKind.rest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced = RbMotion.reduced(context);
    if (reduced) {
      _enter.value = 1;
    } else if (!_started) {
      _enter.forward();
    }
    _started = true;
    _syncTwinkle(reduced);
  }

  @override
  void didUpdateWidget(OnboardingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTwinkle(RbMotion.reduced(context));
  }

  void _syncTwinkle(bool reduced) {
    if (!_hasStars || reduced) {
      _twinkle?.stop();
      return;
    }
    final AnimationController controller =
        _twinkle ??= AnimationController(vsync: this, duration: _twinklePeriod);
    if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _twinkle?.dispose();
    super.dispose();
  }

  IconData _icon() {
    switch (widget.kind) {
      case OnboardingSlideKind.tasks:
        return RbIcons.onboardingTasks;
      case OnboardingSlideKind.split:
        return RbIcons.onboardingSplit;
      case OnboardingSlideKind.focus:
        return RbIcons.focus;
      case OnboardingSlideKind.rest:
        return RbIcons.onboardingRest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final bool reduced = RbMotion.reduced(context);

    final Widget circle = Container(
      width: RbSize.onboardingPlaceholderCircle,
      height: RbSize.onboardingPlaceholderCircle,
      decoration: BoxDecoration(shape: BoxShape.circle, color: colors.card),
      child: Icon(_icon(), size: RbSize.icon, color: colors.primary),
    );

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: RbSize.onboardingPanelAspect,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.softLavender,
            borderRadius: RbRadius.panel,
          ),
          child: FadeTransition(
            opacity: _enter.drive(
              CurveTween(
                curve: const Interval(0, 0.6, curve: Curves.easeOut),
              ),
            ),
            child: Stack(
              children: <Widget>[
                if (_hasStars)
                  Positioned.fill(
                    child: RepaintBoundary(
                      key: const Key('onboarding_stars'),
                      child: _buildStars(colors.primary, reduced),
                    ),
                  ),
                Center(
                  child: ScaleTransition(
                    scale: _enter.drive(
                      Tween<double>(
                        begin: 0.7,
                        end: 1,
                      ).chain(CurveTween(curve: RbMotion.land)),
                    ),
                    child: circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStars(Color color, bool reduced) {
    final Animation<double> clock =
        _twinkle ?? const AlwaysStoppedAnimation<double>(0);
    return AnimatedBuilder(
      animation: clock,
      builder: (BuildContext context, Widget? _) {
        return Stack(
          children: <Widget>[
            for (final _Star star in _stars)
              Align(
                alignment: star.alignment,
                child: _twinkleStar(star, clock.value, reduced, color),
              ),
          ],
        );
      },
    );
  }

  Widget _twinkleStar(_Star star, double t, bool reduced, Color color) {
    // 0..1 berbentuk sinus; tiap bintang punya fase sendiri.
    final double wave = 0.5 + 0.5 * math.sin(2 * math.pi * (t + star.phase));
    final double opacity = reduced ? 1 : 0.35 + 0.65 * wave;
    final double scale = reduced ? 1 : 0.85 + 0.15 * wave;
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Icon(RbIcons.onboardingStar, size: star.size, color: color),
      ),
    );
  }
}
