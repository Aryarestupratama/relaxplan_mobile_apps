import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Baris geser periode pada Jadwal: panah kiri, judul periode (minggu atau
/// bulan, dibacakan saat berubah), dan panah kanan. Target sentuh 48dp.
class PeriodNavigator extends StatelessWidget {
  const PeriodNavigator({
    super.key,
    required this.label,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.previousKey,
    required this.nextKey,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final String previousTooltip;
  final String nextTooltip;
  final Key previousKey;
  final Key nextKey;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.sm),
      child: Row(
        children: <Widget>[
          IconButton(
            key: previousKey,
            tooltip: previousTooltip,
            constraints: const BoxConstraints(
              minWidth: RbSize.touchTarget,
              minHeight: RbSize.touchTarget,
            ),
            onPressed: onPrevious,
            icon: Icon(RbIcons.chevronLeft, color: colors.primary),
          ),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.rbText.h3,
              ),
            ),
          ),
          IconButton(
            key: nextKey,
            tooltip: nextTooltip,
            constraints: const BoxConstraints(
              minWidth: RbSize.touchTarget,
              minHeight: RbSize.touchTarget,
            ),
            onPressed: onNext,
            icon: Icon(RbIcons.chevronRight, color: colors.primary),
          ),
        ],
      ),
    );
  }
}
