import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_focus_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_rest_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_split_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_tasks_illustration.dart';

/// Panel berwarna berisi ilustrasi satu slide Onboarding (SCR-P02, mockup
/// O1 s.d. O4): lavender (tugas), langit (porsi AI), mint (fokus), persik
/// (istirahat). Ilustrasi digambar dengan kode dari bank teks, dekoratif,
/// jadi disembunyikan dari pembaca layar. Teks di dalam gambar tidak ikut
/// skala teks sistem (ia gambar, bukan isi); isi di bawah panel tetap ikut.
///
/// TASK-P155: tiap kali slide dibangun (muncul di layar), satu adegan
/// 1,6 detik diputar sekali (bukan loop) dan tiap ilustrasi membaginya jadi
/// gerak berurutan. Slide terakhir (`rest`) menambah tiga bintang yang
/// berkedip tanpa henti: loop tak hingga ke-1 yang diizinkan (Design bagian
/// 9, OQ-P144), dibungkus `RepaintBoundary`. Ticker berhenti sendiri saat
/// halaman tidak terlihat (`TickerMode`). Pengurangan gerak: semua langsung
/// tampil utuh dan diam.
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
  static const Duration _sceneDuration = Duration(milliseconds: 1600);
  static const Duration _twinklePeriod = Duration(milliseconds: 2800);
  static const List<_Star> _stars = <_Star>[
    _Star(Alignment(-0.50, -0.72), 14, 0),
    _Star(Alignment(0.58, -0.62), 10, 0.33),
    _Star(Alignment(0.20, -0.92), 12, 0.66),
  ];

  late final AnimationController _scene = AnimationController(
    vsync: this,
    duration: _sceneDuration,
  );
  AnimationController? _twinkle;
  bool _started = false;

  bool get _hasStars => widget.kind == OnboardingSlideKind.rest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      _scene.value = 1;
    } else if (!_started) {
      _scene.forward();
    }
    _started = true;
    _syncTwinkle(reduced);
  }

  @override
  void didUpdateWidget(OnboardingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTwinkle(MediaQuery.disableAnimationsOf(context));
  }

  void _syncTwinkle(bool reduced) {
    if (!_hasStars || reduced) {
      _twinkle?.stop();
      return;
    }
    final AnimationController controller = _twinkle ??= AnimationController(
      vsync: this,
      duration: _twinklePeriod,
    );
    if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    _scene.dispose();
    _twinkle?.dispose();
    super.dispose();
  }

  Color _background(RbColors colors) {
    switch (widget.kind) {
      case OnboardingSlideKind.tasks:
        return colors.softLavender;
      case OnboardingSlideKind.split:
        return colors.softSky;
      case OnboardingSlideKind.focus:
        return colors.softMint;
      case OnboardingSlideKind.rest:
        return colors.softPeach;
    }
  }

  Widget _illustration() {
    switch (widget.kind) {
      case OnboardingSlideKind.tasks:
        return OnboardingTasksIllustration(progress: _scene);
      case OnboardingSlideKind.split:
        return OnboardingSplitIllustration(progress: _scene);
      case OnboardingSlideKind.focus:
        return OnboardingFocusIllustration(progress: _scene);
      case OnboardingSlideKind.rest:
        return OnboardingRestIllustration(progress: _scene);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final bool reduced = MediaQuery.disableAnimationsOf(context);

    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: RbSize.onboardingPanelAspect,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _background(colors),
            borderRadius: RbRadius.panel,
          ),
          child: Stack(
            children: <Widget>[
              if (_hasStars)
                Positioned.fill(
                  child: FadeTransition(
                    opacity: _scene.drive(
                      CurveTween(
                        curve: const Interval(
                          0.4,
                          0.8,
                          curve: Curves.easeOut,
                        ),
                      ),
                    ),
                    child: RepaintBoundary(
                      key: const Key('onboarding_stars'),
                      child: _buildStars(colors.primary, reduced),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(RbSize.onboardingPanelInset),
                child: Center(
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) {
                      // Gambar yang lebih tinggi dari panel (layar pendek)
                      // mengecil, bukan terpotong.
                      return MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: box.maxWidth,
                            child: _illustration(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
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
