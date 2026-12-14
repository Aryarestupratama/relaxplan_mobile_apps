import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Pilihan "Seberapa paham kamu hari ini?" (1..3). Hanya refleksi diri;
/// tidak dinilai. Mengetuk pilihan yang sama lagi mengosongkannya.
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
    return Wrap(
      spacing: space.sm,
      runSpacing: space.sm,
      children: <Widget>[
        for (int level = 1; level <= labels.length; level++)
          AppChip(
            key: Key('note_understanding_$level'),
            label: labels[level - 1],
            icon: value == level ? RbIcons.check : null,
            selected: value == level,
            onTap: () => onChanged(value == level ? null : level),
          ),
      ],
    );
  }
}
