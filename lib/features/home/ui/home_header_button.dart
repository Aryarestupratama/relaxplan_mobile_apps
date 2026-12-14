import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Tombol bulat di bar atas Beranda: lingkaran pastel 40dp dengan area
/// sentuh 48dp. Dipakai ikon "Bagi dengan AI" dan avatar (mockup B).
/// Label [tooltip] juga menjadi label pembaca layar.
class HomeHeaderButton extends StatelessWidget {
  const HomeHeaderButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;

  /// Isi lingkaran: ikon atau huruf awal nama.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        label: tooltip,
        excludeSemantics: true,
        onTap: onTap,
        child: InkResponse(
          onTap: onTap,
          radius: RbSize.touchTarget / 2,
          child: SizedBox(
            width: RbSize.touchTarget,
            height: RbSize.touchTarget,
            child: Center(
              child: Container(
                width: RbSize.circleButton,
                height: RbSize.circleButton,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.softLavender,
                  shape: BoxShape.circle,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
