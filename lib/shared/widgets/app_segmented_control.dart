import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu pilihan pada [AppSegmentedControl].
class AppSegment<T> {
  const AppSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Kontrol segmen berbentuk pil di atas `surfaceAlt` (CMP-P07): segmen
/// aktif putih berbayang dengan label tebal. Setiap segmen berarea >= 48dp.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Container(
      padding: EdgeInsets.all(space.xs),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.pill,
      ),
      child: Row(
        children: <Widget>[
          for (final AppSegment<T> segment in segments)
            Expanded(
              child: _SegmentButton<T>(
                segment: segment,
                isSelected: segment.value == selected,
                onTap: () => onChanged(segment.value),
                textStyle: text.small,
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.segment,
    required this.isSelected,
    required this.onTap,
    required this.textStyle,
  });

  final AppSegment<T> segment;
  final bool isSelected;
  final VoidCallback onTap;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      button: true,
      selected: isSelected,
      label: segment.label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.pill,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: context.rbSpace.sm),
          decoration: BoxDecoration(
            color: isSelected ? colors.card : null,
            borderRadius: RbRadius.pill,
            boxShadow: isSelected ? RbShadow.card(colors) : null,
          ),
          child: Text(
            segment.label,
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              color: colors.primary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
