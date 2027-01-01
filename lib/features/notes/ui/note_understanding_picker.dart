import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pilihan "Seberapa paham kamu hari ini?" (1..3), tiga pil selebar sama
/// (mockup 33). Hanya refleksi diri; tidak dinilai. Mengetuk pilihan yang
/// sama lagi mengosongkannya.
class NoteUnderstandingPicker extends StatelessWidget {
  const NoteUnderstandingPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int? value;
  final ValueChanged<int?> onChanged;

  static const List<String> labels = <String>[
    AppTexts.noteUnderstanding1,
    AppTexts.noteUnderstanding2,
    AppTexts.noteUnderstanding3,
  ];

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Row(
      spacing: space.sm,
      children: <Widget>[
        for (int level = 1; level <= labels.length; level++)
          Expanded(
            child: _LevelPill(
              key: Key('note_understanding_$level'),
              label: labels[level - 1],
              selected: value == level,
              onTap: () => onChanged(value == level ? null : level),
            ),
          ),
      ],
    );
  }
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.pill,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: space.sm),
          decoration: BoxDecoration(
            color: selected ? colors.soft : colors.surfaceAlt,
            borderRadius: RbRadius.pill,
            border: Border.all(
              color: selected ? colors.primary : Colors.transparent,
              width: RbSize.borderWidth,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (selected) ...<Widget>[
                Icon(
                  RbIcons.check,
                  size: RbSize.iconStatus,
                  color: colors.primary,
                ),
                SizedBox(width: space.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: text.small.copyWith(
                    color: colors.primary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
