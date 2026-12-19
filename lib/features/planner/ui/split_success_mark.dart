import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';

/// Penanda sukses Terapkan (SCR-P16, TASK-P145): lingkaran `tint` 72 dp
/// membesar 0,8 ke 1,0 (500 ms, easeOutBack); 200 ms kemudian centang
/// tergambar; enam titik kecil menyebar dari 12 ke 28 dp di luar tepi
/// lingkaran lalu memudar dalam 600 ms (bukan konfeti).
///
/// Murni hiasan: arti layar ada di judulnya, jadi disembunyikan dari
/// pembaca layar. Pengurangan gerak: lingkaran dan centang langsung utuh,
/// tanpa titik.
class SplitSuccessMark extends StatefulWidget {
  const SplitSuccessMark({super.key});

  static const Duration circle = Duration(milliseconds: 500);
  static const Duration checkDelay = Duration(milliseconds: 200);
  static const Duration dots = Duration(milliseconds: 600);
  static const int dotCount = 6;

  @override
  State<SplitSuccessMark> createState() => _SplitSuccessMarkState();
}

class _SplitSuccessMarkState extends State<SplitSuccessMark>
    with SingleTickerProviderStateMixin {
  /// Titik mulai saat centang mulai (200 ms) dan berlangsung 600 ms.
  static final Duration _total =
      SplitSuccessMark.checkDelay + SplitSuccessMark.dots;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (RbMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final bool reduced = RbMotion.reduced(context);
    final double totalMs = _total.inMilliseconds.toDouble();
    final Animation<double> scale = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(
          0,
          SplitSuccessMark.circle.inMilliseconds / totalMs,
          curve: RbMotion.land,
        ),
      ),
    );
    final Animation<double> spread = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        SplitSuccessMark.checkDelay.inMilliseconds / totalMs,
        1,
        curve: RbMotion.appear,
      ),
    );

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: RbSize.splitSuccessCircle,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            ScaleTransition(
              scale: scale,
              child: Container(
                width: RbSize.splitSuccessCircle,
                height: RbSize.splitSuccessCircle,
                decoration: BoxDecoration(
                  color: colors.tint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const DrawnCheck(
                  size: RbSize.splitSuccessCheck,
                  delay: SplitSuccessMark.checkDelay,
                ),
              ),
            ),
            if (!reduced)
              AnimatedBuilder(
                animation: spread,
                builder: (BuildContext context, Widget? _) {
                  final double t = spread.value;
                  const double radius = RbSize.splitSuccessCircle / 2;
                  final double distance =
                      radius +
                      RbSize.splitSuccessDotNear +
                      (RbSize.splitSuccessDotFar - RbSize.splitSuccessDotNear) *
                          t;
                  // Memudar sepanjang penyebaran.
                  final double opacity = (1 - t).clamp(0.0, 1.0).toDouble();
                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      for (int i = 0; i < SplitSuccessMark.dotCount; i++)
                        // Sudut 30, 90, 150, ... derajat: tidak ada titik
                        // yang lurus ke samping, jadi tidak terpotong
                        // gulir di sisi kiri.
                        Transform.translate(
                          offset: Offset(
                            distance *
                                math.cos(
                                  math.pi / 6 +
                                      i *
                                          2 *
                                          math.pi /
                                          SplitSuccessMark.dotCount,
                                ),
                            distance *
                                math.sin(
                                  math.pi / 6 +
                                      i *
                                          2 *
                                          math.pi /
                                          SplitSuccessMark.dotCount,
                                ),
                          ),
                          child: Opacity(
                            opacity: opacity,
                            child: Container(
                              key: Key('split_success_dot_$i'),
                              width: RbSize.splitSuccessDot,
                              height: RbSize.splitSuccessDot,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
