import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Menunggu usulan pembagian (SCR-P14): ilustrasi tugas yang dipecah
/// menjadi tiga bagian, judul, keterangan yang berganti, dan "Batal".
/// Pengurangan gerak: tanpa denyut.
class SplitLoadingView extends StatefulWidget {
  const SplitLoadingView({
    required this.onCancel,
    this.title = '',
    this.ready = false,
    this.onFinished,
    super.key,
  });

  /// Nama tugas di kartu ilustrasi.
  final String title;

  /// "Batal": kembali ke formulir dengan isian utuh.
  final VoidCallback onCancel;

  /// Usulan sudah ada; mainkan penutup lalu panggil [onFinished].
  final bool ready;
  final VoidCallback? onFinished;

  /// Langkah berganti tiap 2,5 detik; "Sebentar lagi ya" setelah 10 detik.
  static const Duration stepEvery = Duration(milliseconds: 2500);
  static const Duration patienceAfter = Duration(seconds: 10);

  /// Penutup sebelum pindah ke Pratinjau.
  static const Duration finish = Duration(milliseconds: 850);

  @override
  State<SplitLoadingView> createState() => _SplitLoadingViewState();
}

class _SplitLoadingViewState extends State<SplitLoadingView>
    with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  late final AnimationController _finish = AnimationController(
    vsync: this,
    duration: SplitLoadingView.finish,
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
      if (widget.ready) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onFinished?.call();
          }
        });
      }
    } else if (widget.ready) {
      _beginFinish();
    } else {
      _pulse.repeat(reverse: true, min: 0.5, max: 1);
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
    _pulse.value = 1;
    _stepTimer?.cancel();
    _patienceTimer?.cancel();
    _finish.forward();
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _patienceTimer?.cancel();
    _pulse.dispose();
    _finish.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    Widget line(double factor) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: factor,
      child: Container(
        height: space.xs,
        margin: EdgeInsets.only(bottom: space.xs),
        decoration: BoxDecoration(
          color: colors.soft,
          borderRadius: RbRadius.pill,
        ),
      ),
    );
    Widget part(int i) => Expanded(
      child: Container(
        key: Key('split_part_$i'),
        padding: EdgeInsets.fromLTRB(space.sm, space.sm, space.sm, space.xs),
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: RbRadius.input,
        ),
        child: Column(children: <Widget>[line(0.8), line(1)]),
      ),
    );
    Widget stem() => Container(
      width: RbSize.borderWidthSelected,
      height: space.md,
      color: colors.textMuted,
    );

    return Column(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(space.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    padding: EdgeInsets.all(space.md),
                    decoration: BoxDecoration(
                      color: colors.soft,
                      borderRadius: RbRadius.panel,
                    ),
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(space.sm),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: RbRadius.input,
                          ),
                          child: Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: text.small.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        stem(),
                        FractionallySizedBox(
                          widthFactor: 2 / 3,
                          child: Container(
                            height: RbSize.borderWidthSelected,
                            color: colors.textMuted,
                          ),
                        ),
                        Row(
                          children: <Widget>[
                            for (int i = 0; i < 3; i++)
                              Expanded(child: Center(child: stem())),
                          ],
                        ),
                        FadeTransition(
                          opacity: _pulse,
                          child: Row(
                            children: <Widget>[
                              part(0),
                              SizedBox(width: space.sm),
                              part(1),
                              SizedBox(width: space.sm),
                              part(2),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: space.lg),
                Semantics(
                  liveRegion: true,
                  container: true,
                  child: Text(AppTexts.splitLoadingTitle, style: text.h2),
                ),
                SizedBox(height: space.xs),
                Text(AppTexts.splitLoadingSteps[_step], style: text.small),
                if (_patient)
                  Text(
                    AppTexts.splitLoadingPatience,
                    key: const Key('split_loading_patience'),
                    style: text.caption.copyWith(color: colors.textSecondary),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(space.md),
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
}
