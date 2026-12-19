import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';
import 'package:relaxplan/shared/widgets/floating.dart';

/// Menunggu usulan pembagian (SCR-P14, mockup 10 dan 14, TASK-P145): panel
/// `tint` 200 dp berisi empat blok pil yang tumbuh bergantian, satu sparkle
/// melayang, dan dua titik berkedip; judul, langkah yang berganti tiap
/// 2,5 detik, tiga baris kerangka yang berdenyut, dan "Batal".
///
/// Usulan tiba ([ready] true): blok merapat 400 ms, sparkle menjadi
/// [DrawnCheck], tahan 300 ms, lalu [onFinished] dipanggil agar layar
/// pindah ke Pratinjau. Selama menunggu, gerak hanya berulang selama layar
/// ini tampil (bukan salah satu dari tiga loop tak hingga, OQ-P144) dan
/// berhenti saat [ready] atau layar berganti.
///
/// Pengurangan gerak: blok langsung utuh, tanpa gerak; teks langkah tetap
/// berganti. "Batal" tetap tersedia sepanjang menunggu (OQ-P146).
class SplitLoadingView extends StatefulWidget {
  const SplitLoadingView({
    required this.onCancel,
    this.ready = false,
    this.onFinished,
    super.key,
  });

  /// "Batal": kembali ke formulir dengan isian utuh.
  final VoidCallback onCancel;

  /// Usulan sudah ada; mainkan penutup lalu panggil [onFinished].
  final bool ready;
  final VoidCallback? onFinished;

  static const int skeletonRows = 3;

  /// Langkah berganti tiap 2,5 detik; "Sebentar lagi ya" setelah 10 detik.
  static const Duration stepEvery = Duration(milliseconds: 2500);
  static const Duration patienceAfter = Duration(seconds: 10);

  /// Blok tumbuh: 4 blok, jeda 150 ms, masing-masing 500 ms.
  static const Duration blockGrow = Duration(milliseconds: 500);
  static const Duration blockStagger = Duration(milliseconds: 150);

  /// Penutup: blok merapat 400 ms; centang menggambar 450 ms mulai 100 ms;
  /// tahan 300 ms sebelum pindah.
  static const Duration merge = Duration(milliseconds: 400);
  static const Duration finish = Duration(milliseconds: 850);

  /// Lebar tiap blok (bagian dari lebar dalam panel) dan blok yang bergeser.
  static const List<double> blockWidths = <double>[0.55, 0.8, 0.4, 0.65];
  static const int shiftingBlock = 1;

  @override
  State<SplitLoadingView> createState() => _SplitLoadingViewState();
}

class _SplitLoadingViewState extends State<SplitLoadingView>
    with TickerProviderStateMixin {
  static final Duration _growTotal =
      SplitLoadingView.blockStagger *
          (SplitLoadingView.blockWidths.length - 1) +
      SplitLoadingView.blockGrow;

  late final AnimationController _grow = AnimationController(
    vsync: this,
    duration: _growTotal,
  );
  late final AnimationController _finish = AnimationController(
    vsync: this,
    duration: SplitLoadingView.finish,
  );

  /// Detik sejak layar tampil; sumber gerak berulang (geser, kedip, denyut).
  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (Duration elapsed) => _time.value = elapsed.inMicroseconds / 1e6,
  );
  Timer? _stepTimer;
  Timer? _patienceTimer;
  int _step = 0;
  bool _patient = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _finish.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        widget.onFinished?.call();
      }
    });
    _stepTimer = Timer.periodic(SplitLoadingView.stepEvery, (Timer _) {
      if (mounted && _step < AppTexts.splitLoadingSteps.length - 1) {
        setState(() => _step++);
      }
    });
    _patienceTimer = Timer(SplitLoadingView.patienceAfter, () {
      if (mounted && !widget.ready) {
        setState(() => _patient = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (RbMotion.reduced(context)) {
      _grow.value = 1;
      if (widget.ready) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onFinished?.call();
          }
        });
      }
      return;
    }
    if (widget.ready) {
      _grow.value = 1;
      _beginFinish();
    } else {
      _grow.forward();
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(SplitLoadingView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.ready && widget.ready && !RbMotion.reduced(context)) {
      _beginFinish();
    }
  }

  void _beginFinish() {
    _ticker.stop();
    _stepTimer?.cancel();
    _patienceTimer?.cancel();
    if (!_grow.isCompleted) {
      _grow.forward();
    }
    _finish.forward();
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _patienceTimer?.cancel();
    _ticker.dispose();
    _grow.dispose();
    _finish.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool reduced = RbMotion.reduced(context);

    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.lg,
              space.screenPadding,
              space.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ExcludeSemantics(
                  child: RepaintBoundary(
                    child: _Panel(
                      grow: _grow,
                      finish: _finish,
                      time: _time,
                      ready: widget.ready,
                      reduced: reduced,
                    ),
                  ),
                ),
                SizedBox(height: space.xl),
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: Text(AppTexts.splitLoadingTitle, style: text.h3),
                ),
                SizedBox(height: space.xs),
                AnimatedSwitcher(
                  duration: RbMotion.resolve(context, RbMotion.appearShort),
                  child: Align(
                    key: ValueKey<int>(_step),
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      AppTexts.splitLoadingSteps[_step],
                      style: text.small,
                    ),
                  ),
                ),
                if (_patient) ...<Widget>[
                  SizedBox(height: space.xs),
                  Text(
                    AppTexts.splitLoadingPatience,
                    key: const Key('split_loading_patience'),
                    style: text.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
                SizedBox(height: space.xl),
                ExcludeSemantics(
                  child: RepaintBoundary(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _time,
                      builder: (BuildContext context, double t, Widget? _) =>
                          Column(
                            children: <Widget>[
                              for (
                                int i = 1;
                                i <= SplitLoadingView.skeletonRows;
                                i++
                              ) ...<Widget>[
                                if (i > 1) SizedBox(height: space.sm),
                                Opacity(
                                  opacity: reduced ? 1 : _pulse(t, i),
                                  child: _SkeletonRow(
                                    key: Key('split_skeleton_$i'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.xs,
            space.screenPadding,
            space.md,
          ),
          // Tersembunyi (ruangnya tetap) saat usulan sudah tiba: tidak ada
          // lagi yang dibatalkan.
          child: Visibility(
            key: const Key('split_loading_cancel_gate'),
            visible: !widget.ready,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: TextButton(
              key: const Key('split_loading_cancel'),
              style: TextButton.styleFrom(
                minimumSize: const Size(RbSize.touchTarget, RbSize.touchTarget),
                foregroundColor: colors.primary,
                textStyle: text.button,
              ),
              onPressed: widget.onCancel,
              child: const Text(AppTexts.cancel),
            ),
          ),
        ),
      ],
    );
  }

  /// Denyut kerangka: opasitas 0,6 ke 1,0, periode 1,8 detik, fase tiap
  /// baris bergeser seperempat periode (bukan shimmer gradien).
  static double _pulse(double seconds, int row) {
    final double phase = seconds / 1.8 - row * 0.25;
    return 0.8 + 0.2 * math.sin(2 * math.pi * phase);
  }
}

/// Panel `tint`: empat blok pil, sparkle (menjadi centang saat siap), dan
/// dua titik berkedip.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.grow,
    required this.finish,
    required this.time,
    required this.ready,
    required this.reduced,
  });

  final Animation<double> grow;
  final Animation<double> finish;
  final ValueNotifier<double> time;
  final bool ready;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Container(
      height: RbSize.splitLoadingPanelHeight,
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: RbRadius.panel,
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final double inner = box.maxWidth - space.lg * 2;
          return AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[grow, finish, time]),
            builder: (BuildContext context, Widget? _) {
              final double t = time.value;
              final double m = RbMotion.appear.transform(
                (finish.value *
                        SplitLoadingView.finish.inMilliseconds /
                        SplitLoadingView.merge.inMilliseconds)
                    .clamp(0.0, 1.0)
                    .toDouble(),
              );
              return Stack(
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(start: space.lg),
                      child: _Blocks(
                        inner: inner,
                        grow: grow.value,
                        merge: m,
                        shift: reduced
                            ? 0
                            : RbMotion.shift * math.sin(math.pi * (t / 3 % 1)),
                        color: colors.soft,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: space.md,
                    end: space.md,
                    child: SizedBox.square(
                      dimension: RbSize.splitLoadingSparkle,
                      child: ready
                          ? DrawnCheck(
                              size: RbSize.splitLoadingSparkle,
                              delay: const Duration(milliseconds: 100),
                            )
                          : Floating(
                              period: const Duration(seconds: 3),
                              child: Icon(
                                RbIcons.ai,
                                size: RbSize.splitLoadingSparkle,
                                color: colors.primary,
                              ),
                            ),
                    ),
                  ),
                  PositionedDirectional(
                    end: space.xl,
                    top: RbSize.splitLoadingPanelHeight / 2,
                    child: _Dot(
                      opacity: _blink(t, 2.2, m),
                      color: colors.primary,
                    ),
                  ),
                  PositionedDirectional(
                    start: space.lg,
                    bottom: space.md,
                    child: _Dot(
                      opacity: _blink(t, 3.1, m),
                      color: colors.primary,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Kedip titik: opasitas 0,35 ke 1,0 menurut [period] detik; memudar
  /// bersama penutup. Pengurangan gerak: tetap terang.
  double _blink(double seconds, double period, double merge) {
    if (reduced) {
      return 1 - merge;
    }
    final double wave = 0.5 + 0.5 * math.sin(2 * math.pi * seconds / period);
    return (0.35 + 0.65 * wave) * (1 - merge);
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.opacity, required this.color});

  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0).toDouble(),
      child: Container(
        width: RbSize.splitLoadingDot,
        height: RbSize.splitLoadingDot,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Empat blok pil: tumbuh kiri ke kanan bergantian (easeOutBack, 500 ms,
/// jeda 150 ms), satu bergeser 8 dp lalu kembali, lalu merapat saat siap.
class _Blocks extends StatelessWidget {
  const _Blocks({
    required this.inner,
    required this.grow,
    required this.merge,
    required this.shift,
    required this.color,
  });

  final double inner;

  /// Nilai controller tumbuh, 0..1.
  final double grow;

  /// Kemajuan merapat, 0..1.
  final double merge;
  final double shift;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const List<double> factors = SplitLoadingView.blockWidths;
    final double total = _growTotalMs;
    final double maxWidth = inner * factors.reduce(math.max);
    final double gap =
        RbSize.splitLoadingBlockGap + (2 - RbSize.splitLoadingBlockGap) * merge;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < factors.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: gap),
          Transform.translate(
            offset: Offset(
              i == SplitLoadingView.shiftingBlock ? shift * (1 - merge) : 0,
              0,
            ),
            child: Container(
              key: Key('split_block_$i'),
              width: _lerp(
                inner *
                    factors[i] *
                    Interval(
                      i * SplitLoadingView.blockStagger.inMilliseconds / total,
                      (i * SplitLoadingView.blockStagger.inMilliseconds +
                              SplitLoadingView.blockGrow.inMilliseconds) /
                          total,
                      curve: RbMotion.land,
                    ).transform(grow),
                maxWidth,
                merge,
              ),
              height: RbSize.splitLoadingBlockHeight,
              decoration: BoxDecoration(
                color: color,
                borderRadius: RbRadius.pill,
              ),
            ),
          ),
        ],
      ],
    );
  }

  static double get _growTotalMs =>
      (SplitLoadingView.blockStagger.inMilliseconds *
                  (SplitLoadingView.blockWidths.length - 1) +
              SplitLoadingView.blockGrow.inMilliseconds)
          .toDouble();

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// Satu baris kerangka: kartu pastel dengan lingkaran di kiri dan dua
/// batang teks di sebelahnya (mockup 14).
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    Widget bar(double widthFactor) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: RbSize.skeletonBarHeight,
        decoration: BoxDecoration(
          color: colors.border,
          borderRadius: RbRadius.pill,
        ),
      ),
    );

    return Container(
      height: RbSize.skeletonRowHeight,
      padding: EdgeInsets.symmetric(horizontal: space.md),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.card,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: RbSize.skeletonAvatar,
            height: RbSize.skeletonAvatar,
            decoration: BoxDecoration(
              color: colors.border,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              // Lebar penuh agar batang rata kiri menurut `widthFactor`.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                bar(0.4),
                SizedBox(height: space.xs),
                bar(0.75),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
