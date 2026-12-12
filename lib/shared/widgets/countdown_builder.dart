import 'dart:async';

import 'package:flutter/widgets.dart';

/// Membangun ulang anaknya tiap detik sampai [until] tercapai. Sisa waktu
/// dihitung dari jam [now] (bukan dari jumlah ketukan), jadi tetap benar
/// setelah aplikasi sempat di latar belakang (RULE-P075). Berhenti sendiri
/// saat sisa waktu habis.
class CountdownBuilder extends StatefulWidget {
  const CountdownBuilder({
    required this.until,
    required this.now,
    required this.builder,
    super.key,
  });

  final DateTime until;
  final DateTime Function() now;

  /// Dipanggil dengan sisa waktu (tidak pernah negatif).
  final Widget Function(BuildContext context, Duration remaining) builder;

  @override
  State<CountdownBuilder> createState() => _CountdownBuilderState();
}

class _CountdownBuilderState extends State<CountdownBuilder> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _compute();
    _startIfNeeded();
  }

  @override
  void didUpdateWidget(CountdownBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.until != widget.until) {
      _timer?.cancel();
      _timer = null;
      _remaining = _compute();
      _startIfNeeded();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _compute() {
    final Duration left = widget.until.difference(widget.now());
    return left.isNegative ? Duration.zero : left;
  }

  void _startIfNeeded() {
    if (_remaining == Duration.zero) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final Duration left = _compute();
      if (!mounted) {
        return;
      }
      if (left != _remaining) {
        setState(() => _remaining = left);
      }
      if (left == Duration.zero) {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _remaining);
}
