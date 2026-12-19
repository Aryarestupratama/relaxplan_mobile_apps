import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';

/// Angka naik dari 0 ke [value] (TASK-P144, 600 ms). Angka tabular agar
/// lebar tidak bergoyang. Bila [value] berubah, naik dari angka yang
/// sedang tampil. Pengurangan gerak: langsung menampilkan [value].
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    this.duration = RbMotion.countUp,
    this.style,
    this.format,
  });

  final int value;
  final Duration duration;
  final TextStyle? style;

  /// Bentuk teks dari angka, mis. `(v) => '$v%'`.
  final String Function(int value)? format;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = (style ?? DefaultTextStyle.of(context).style)
        .copyWith(
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        );
    String label(int v) => format?.call(v) ?? '$v';
    if (RbMotion.reduced(context)) {
      return Text(label(value), style: base);
    }
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: duration,
      curve: RbMotion.appear,
      builder: (BuildContext context, int v, Widget? _) =>
          Text(label(v), style: base),
    );
  }
}
