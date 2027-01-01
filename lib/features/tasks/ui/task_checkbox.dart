import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kotak centang bulat pada kartu tugas: 24dp tampak, area sentuh 48dp
/// (CMP-P03). Makna centang juga tersedia sebagai label pembaca layar.
class TaskCheckbox extends StatefulWidget {
  const TaskCheckbox({
    super.key,
    required this.checked,
    required this.label,
    required this.onChanged,
  });

  final bool checked;

  /// Label pembaca layar, mis. "Tandai selesai: Laporan".
  final String label;
  final VoidCallback onChanged;

  @override
  State<TaskCheckbox> createState() => _TaskCheckboxState();
}

class _TaskCheckboxState extends State<TaskCheckbox>
    with SingleTickerProviderStateMixin {
  /// Membesar sedikit lalu kembali saat berubah menjadi selesai (P150).
  /// Hanya pada perubahan, bukan saat kartu pertama kali tampil.
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: RbMotion.check,
  );
  late final Animation<double> _scale = TweenSequence<double>(
    <TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1, end: 1.18),
        weight: 40,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.18, end: 1),
        weight: 60,
      ),
    ],
  ).animate(CurvedAnimation(parent: _pop, curve: RbMotion.curve));

  /// Tampil tercentang dulu, baru disimpan, agar animasinya terlihat
  /// sebelum barisnya pindah.
  bool _pending = false;

  Future<void> _tap() async {
    if (_pending) return;
    final VoidCallback onChanged = widget.onChanged;
    if (widget.checked) return onChanged();
    unawaited(HapticFeedback.lightImpact());
    if (RbMotion.reduced(context)) return onChanged();
    setState(() => _pending = true);
    unawaited(_pop.forward(from: 0));
    await Future<void>.delayed(RbMotion.slow);
    onChanged();
    await Future<void>.delayed(RbMotion.slow);
    if (mounted) setState(() => _pending = false);
  }

  @override
  void didUpdateWidget(TaskCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.checked &&
        !oldWidget.checked &&
        !_pending &&
        !RbMotion.reduced(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final bool checked = widget.checked || _pending;

    // `container: true` menjadikannya node semantik sendiri; tanpa itu label
    // dan aksinya melebur ke kartu yang dapat diketuk di sekitarnya.
    return Semantics(
      container: true,
      button: true,
      checked: checked,
      label: widget.label,
      excludeSemantics: true,
      onTap: _tap,
      child: InkResponse(
        onTap: _tap,
        radius: RbSize.touchTarget / 2,
        child: SizedBox(
          width: RbSize.touchTarget,
          height: RbSize.touchTarget,
          child: Center(
            child: ScaleTransition(
              scale: _scale,
              child: AnimatedContainer(
                duration: RbMotion.resolve(context, RbMotion.check),
                curve: RbMotion.curve,
                width: RbSize.checkbox,
                height: RbSize.checkbox,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: checked ? colors.primary : colors.card,
                  border: Border.all(
                    color: checked ? colors.primary : colors.inputBorder,
                    width: RbSize.borderWidthSelected,
                  ),
                ),
                child: checked
                    // Centang tersingkap dari kiri ke kanan.
                    ? AnimatedBuilder(
                        animation: _pop,
                        builder: (BuildContext context, Widget? child) =>
                            ShaderMask(
                              blendMode: BlendMode.dstIn,
                              shaderCallback: (Rect bounds) {
                                final double t = _pop.isAnimating
                                    ? _pop.value
                                    : 1;
                                return LinearGradient(
                                  colors: const <Color>[
                                    Color(0xFF000000),
                                    Color(0x00000000),
                                  ],
                                  stops: <double>[t, t],
                                ).createShader(bounds);
                              },
                              child: child,
                            ),
                        child: Icon(
                          RbIcons.check,
                          size: RbSize.iconSmall,
                          color: colors.onPrimary,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
