import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/time_wheel_dialog.dart';

/// Kolom jam di panel atur ulang pratinjau (mockup 15): label di atas,
/// kotak bertepi berisi jam ("08.00") dan panah bawah. Ketukan membuka
/// pemilih jam; hasilnya dikirim sebagai `HH:mm`.
class SplitTimeField extends StatelessWidget {
  const SplitTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;

  /// `HH:mm`.
  final String value;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final ({int hour, int minute})? parsed = FloatingTime.parseTime(value);
    final TimeOfDay? picked = await showTimeWheel(
      context: context,
      initialTime: TimeOfDay(
        hour: parsed?.hour ?? 8,
        minute: parsed?.minute ?? 0,
      ),
    );
    if (picked == null) {
      return;
    }
    onChanged(FloatingTime.formatTime(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: text.small.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: space.xs),
        Semantics(
          button: true,
          label: '$label, ${TaskLabels.time(value)}',
          excludeSemantics: true,
          child: InkWell(
            onTap: () => _pick(context),
            borderRadius: RbRadius.input,
            child: Container(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              padding: EdgeInsets.symmetric(horizontal: space.md),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: RbRadius.input,
                border: Border.all(color: colors.inputBorder),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      TaskLabels.time(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.body,
                    ),
                  ),
                  Icon(
                    RbIcons.expand,
                    size: RbSize.iconSmall,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
