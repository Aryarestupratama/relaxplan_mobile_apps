import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Pemilih jam 24 jam berbentuk dua roda (jam dan menit), pengganti dial
/// bawaan yang penanda pilihannya menimpa angka di sekitarnya.
Future<TimeOfDay?> showTimeWheel({
  required BuildContext context,
  required TimeOfDay initialTime,
}) => showAppDialog<TimeOfDay>(
  context: context,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (_) => _TimeWheelDialog(initialTime),
);

class _TimeWheelDialog extends StatefulWidget {
  const _TimeWheelDialog(this.initial);

  final TimeOfDay initial;

  @override
  State<_TimeWheelDialog> createState() => _TimeWheelDialogState();
}

class _TimeWheelDialogState extends State<_TimeWheelDialog> {
  late int _hour = widget.initial.hour;
  late int _minute = widget.initial.minute;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final double extent = math.max(
      52,
      MediaQuery.textScalerOf(context).scale(36),
    );

    return Dialog(
      key: const Key('time_wheel_dialog'),
      backgroundColor: colors.card,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(space.xl),
        child: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(AppTexts.pickTime, style: text.h3),
              ),
              SizedBox(height: space.lg),
              SizedBox(
                height: extent * 3,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    // Pita penanda pilihan, di belakang angka.
                    Container(
                      height: extent,
                      decoration: BoxDecoration(
                        color: colors.soft,
                        borderRadius: RbRadius.card,
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _Wheel(
                            key: const Key('time_wheel_hour'),
                            label: 'Jam',
                            count: 24,
                            value: _hour,
                            extent: extent,
                            onChanged: (int v) => setState(() => _hour = v),
                          ),
                        ),
                        Text(':', style: text.h1),
                        Expanded(
                          child: _Wheel(
                            key: const Key('time_wheel_minute'),
                            label: 'Menit',
                            count: 60,
                            value: _minute,
                            extent: extent,
                            onChanged: (int v) => setState(() => _minute = v),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: space.lg),
              TapShrink(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(TimeOfDay(hour: _hour, minute: _minute)),
                  child: Text(MaterialLocalizations.of(context).okButtonLabel),
                ),
              ),
              SizedBox(height: space.xs),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(AppTexts.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Wheel extends StatefulWidget {
  const _Wheel({
    super.key,
    required this.label,
    required this.count,
    required this.value,
    required this.extent,
    required this.onChanged,
  });

  final String label;
  final int count;
  final int value;
  final double extent;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int item) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToItem(item);
    } else {
      _controller.animateToItem(
        item,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  String _two(int v) => (v % widget.count).toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;

    return Semantics(
      container: true,
      label: widget.label,
      value: _two(widget.value),
      increasedValue: _two(widget.value + 1),
      decreasedValue: _two(widget.value - 1),
      onIncrease: () => _goTo(_controller.selectedItem + 1),
      onDecrease: () => _goTo(_controller.selectedItem - 1),
      excludeSemantics: true,
      // Tanpa jumlah anak, roda berputar terus (23 lalu kembali ke 00).
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: widget.extent,
        physics: const FixedExtentScrollPhysics(),
        diameterRatio: 100,
        onSelectedItemChanged: (int i) {
          HapticFeedback.selectionClick();
          widget.onChanged(i % widget.count);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (BuildContext context, int i) {
            final bool selected = i % widget.count == widget.value;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _goTo(i),
              child: Center(
                child: Text(
                  _two(i),
                  style: selected
                      ? text.h1.copyWith(color: colors.primary)
                      : text.h3.copyWith(color: colors.textSecondary),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
