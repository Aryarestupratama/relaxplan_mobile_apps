import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// "Waktu per hari" sebagai stepper (mockup 9): label di kiri, tombol
/// kurang, nilai ("2 jam"), dan tombol tambah di kanan, dengan keterangan di
/// bawahnya. Langkah dan batas dari [AppConstants].
///
/// Kunci: `split_minutes_value`, `split_minutes_decrease`,
/// `split_minutes_increase`.
class SplitMinutesStepper extends StatelessWidget {
  const SplitMinutesStepper({
    super.key,
    required this.minutes,
    required this.onChanged,
  });

  final int minutes;
  final ValueChanged<int> onChanged;

  /// Bagian lebar baris yang boleh dipakai gugus tombol dan nilai.
  static const double _clusterFraction = 0.6;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String value = TaskLabels.estimate(minutes);
    final bool canDecrease = minutes > AppConstants.splitMinutesMin;
    final bool canIncrease = minutes < AppConstants.splitMinutesMax;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            return Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    AppTexts.splitMinutesLabel,
                    style: text.small.copyWith(color: colors.primary),
                  ),
                ),
                // Gugus tombol dan nilai dibatasi agar nilai panjang
                // ("1 jam 15 mnt") turun baris pada teks besar, bukan
                // meluap; label mengambil sisanya.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: box.maxWidth * _clusterFraction,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _RoundButton(
                        buttonKey: const Key('split_minutes_decrease'),
                        tooltip: AppTexts.splitMinutesDecrease,
                        icon: RbIcons.minus,
                        onPressed: canDecrease
                            ? () => onChanged(
                                minutes - AppConstants.splitMinutesStep,
                              )
                            : null,
                      ),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: RbSize.touchTarget,
                          ),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              value,
                              key: const Key('split_minutes_value'),
                              textAlign: TextAlign.center,
                              style: text.body.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _RoundButton(
                        buttonKey: const Key('split_minutes_increase'),
                        tooltip: AppTexts.splitMinutesIncrease,
                        icon: RbIcons.add,
                        onPressed: canIncrease
                            ? () => onChanged(
                                minutes + AppConstants.splitMinutesStep,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        SizedBox(height: space.xs),
        Text(
          AppTexts.splitMinutesHint,
          style: text.small.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

/// Tombol bulat bergaris 40dp dengan area sentuh 48dp.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final bool enabled = onPressed != null;
    final Color ink = enabled ? colors.primary : colors.textMuted;

    return IconButton(
      key: buttonKey,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: RbSize.touchTarget,
        minHeight: RbSize.touchTarget,
      ),
      onPressed: onPressed,
      icon: Container(
        width: RbSize.circleButton,
        height: RbSize.circleButton,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? colors.inputBorder : colors.border,
            width: RbSize.borderWidth,
          ),
        ),
        child: Icon(icon, size: RbSize.iconSmall, color: ink),
      ),
    );
  }
}
