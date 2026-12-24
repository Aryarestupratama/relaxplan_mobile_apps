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

/// Menunggu usulan pembagian (SCR-P14, mockup 14): panel `tint` berisi
/// sparkle yang berdenyut dengan riak di sekelilingnya dan lima batang porsi
/// harian yang tumbuh lalu naik turun seperti sedang disusun; judul,
/// keterangan yang berganti tiap 2,5 detik, tiga baris kerangka, dan "Batal".
///
/// Usulan tiba ([ready] true): batang merata 400 ms, sparkle menjadi
/// [DrawnCheck], tahan 300 ms, lalu [onFinished] dipanggil agar layar
/// pindah ke Pratinjau. Selama menunggu, gerak hanya berulang selama layar
/// ini tampil (bukan salah satu dari tiga loop tak hingga, OQ-P144) dan
/// berhenti saat [ready] atau layar berganti.
///
/// Pengurangan gerak: batang langsung utuh, tanpa gerak; teks langkah tetap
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

  /// Batang tumbuh: 5 batang, jeda 100 ms, masing-masing 500 ms.
  static const Duration barGrow = Duration(milliseconds: 500);
  static const Duration barStagger = Duration(milliseconds: 100);

  /// Penutup: batang merata 400 ms; centang menggambar 450 ms mulai 100 ms;
  /// tahan 300 ms sebelum pindah.
  static const Duration merge = Duration(milliseconds: 400);
  static const Duration finish = Duration(milliseconds: 850);

  /// Tinggi tiap batang (bagian dari tinggi penuh) dan tinggi saat merata.
  static const List<double> barHeights = <double>[0.55, 0.8, 0.4, 0.9, 0.65];
  static const double mergedHeight = 0.7;

  @override
  State<SplitLoadingView> createState() => _SplitLoadingViewState();
}

class _SplitLoadingViewState extends State<SplitLoadingView>
    with TickerProviderStateMixin {
  static final Duration _growTotal =
      SplitLoadingView.barStagger * (SplitLoadingView.barHeights.length - 1) +
      SplitLoadingView.barGrow;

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
                  child: Text(AppTexts.splitLoadingTitle, style: text.h2),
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

/// Panel `tint`: inti sparkle (menjadi centang saat siap) dengan dua riak,
/// di atas lima batang porsi harian.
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
      child: AnimatedBuilder(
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
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox.square(
                dimension: RbSize.splitLoadingHalo,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    if (!reduced)
                      for (int i = 0; i < 2; i++)
                        _Ripple(
                          // Dua riak berselang setengah periode 2,4 detik.
                          progress: (t / 2.4 + i / 2) % 1,
                          fade: 1 - m,
                          color: colors.primary,
                        ),
                    Transform.scale(
                      scale: reduced
                          ? 1
                          : 1 +
                                0.05 *
                                    math.sin(2 * math.pi * t / 1.8) *
                                    (1 - m),
                      child: Container(
                        width: RbSize.splitLoadingCore,
                        height: RbSize.splitLoadingCore,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.card,
                          shape: BoxShape.circle,
                        ),
                        child: ready
                            ? const DrawnCheck(
                                size: RbSize.splitLoadingSparkle,
                                delay: Duration(milliseconds: 100),
                              )
                            : Icon(
                                RbIcons.ai,
                                size: RbSize.splitLoadingSparkle,
                                color: colors.primary,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: space.md),
              _Bars(
                grow: grow.value,
                merge: m,
                seconds: reduced ? null : t,
                color: colors.soft,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Cincin tipis yang melebar dari inti lalu memudar.
class _Ripple extends StatelessWidget {
  const _Ripple({
    required this.progress,
    required this.fade,
    required this.color,
  });

  /// Kemajuan satu riak, 0..1.
  final double progress;
  final double fade;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double size =
        RbSize.splitLoadingCore +
        (RbSize.splitLoadingHalo - RbSize.splitLoadingCore) * progress;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.3 * (1 - progress) * fade),
          width: RbSize.borderWidthSelected,
        ),
      ),
    );
  }
}

/// Lima batang porsi: tumbuh bergantian (easeOutBack), naik turun selama
/// menunggu, lalu merata saat siap.
class _Bars extends StatelessWidget {
  const _Bars({
    required this.grow,
    required this.merge,
    required this.seconds,
    required this.color,
  });

  /// Nilai controller tumbuh, 0..1.
  final double grow;

  /// Kemajuan merata, 0..1.
  final double merge;

  /// Detik berjalan; `null` berarti tanpa gerak.
  final double? seconds;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double gap = context.rbSpace.sm;

    return SizedBox(
      // Ruang lebih untuk pantulan easeOutBack.
      height: RbSize.splitLoadingBarMax * 1.15,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (
            int i = 0;
            i < SplitLoadingView.barHeights.length;
            i++
          ) ...<Widget>[
            if (i > 0) SizedBox(width: gap),
            Container(
              key: Key('split_block_$i'),
              width: RbSize.splitLoadingBarWidth,
              height: RbSize.splitLoadingBarMax * _height(i),
              decoration: BoxDecoration(
                color: color,
                borderRadius: RbRadius.input,
              ),
            ),
          ],
        ],
      ),
    );
  }

  double _height(int i) {
    final int stagger = SplitLoadingView.barStagger.inMilliseconds;
    final int duration = SplitLoadingView.barGrow.inMilliseconds;
    final int total =
        stagger * (SplitLoadingView.barHeights.length - 1) + duration;
    final double grown = Interval(
      i * stagger / total,
      (i * stagger + duration) / total,
      curve: RbMotion.land,
    ).transform(grow);
    final double? t = seconds;
    final double wave = t == null
        ? 0
        : 0.15 * math.sin(2 * math.pi * (t / 1.8 - i * 0.2));
    final double waiting = SplitLoadingView.barHeights[i] + wave;
    final double target =
        waiting + (SplitLoadingView.mergedHeight - waiting) * merge;
    return math.max(0, target * grown);
  }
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
          color: colors.soft,
          borderRadius: RbRadius.pill,
        ),
      ),
    );

    return Container(
      height: RbSize.skeletonRowHeight,
      padding: EdgeInsets.symmetric(horizontal: space.md),
      decoration: BoxDecoration(
        color: colors.tint,
        borderRadius: RbRadius.card,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: RbSize.skeletonAvatar,
            height: RbSize.skeletonAvatar,
            decoration: BoxDecoration(
              color: colors.soft,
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
