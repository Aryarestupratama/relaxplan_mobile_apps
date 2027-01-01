import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Sheet "Waktu pengingat" (FR-P010): kotak centang per selisih. Hasilnya
/// (himpunan menit sebelum tenggat, boleh kosong) dikembalikan lewat
/// `Navigator.pop`; menutup tanpa menyimpan mengembalikan `null`.
abstract final class ReminderOffsetsSheet {
  static Future<Set<int>?> show(
    BuildContext context, {
    required String currentOffsets,
  }) {
    return AppBottomSheet.show<Set<int>>(
      context,
      title: AppTexts.settingsOffsetsSheetTitle,
      builder: (sheetContext) => _OffsetsBody(currentOffsets: currentOffsets),
    );
  }
}

class _OffsetsBody extends StatefulWidget {
  const _OffsetsBody({required this.currentOffsets});

  final String currentOffsets;

  @override
  State<_OffsetsBody> createState() => _OffsetsBodyState();
}

class _OffsetsBodyState extends State<_OffsetsBody> {
  late final List<int> _options = SettingsChoices.offsetOptions(
    widget.currentOffsets,
  );
  late final Set<int> _selected = SettingsChoices.currentOffsets(
    widget.currentOffsets,
  ).toSet();

  void _toggle(int minutes, {required bool on}) {
    setState(() {
      if (on) {
        _selected.add(minutes);
      } else {
        _selected.remove(minutes);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        0,
        space.screenPadding,
        space.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppTexts.settingsOffsetsHint,
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.md),
          for (final int minutes in _options)
            CheckboxListTile(
              key: Key('offset_$minutes'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _selected.contains(minutes),
              onChanged: (bool? value) => _toggle(minutes, on: value ?? false),
              title: Text(
                SettingsChoices.offsetLabel(minutes),
                style: text.body,
              ),
            ),
          SizedBox(height: space.md),
          TapShrink(
            child: FilledButton(
              key: const Key('offsets_save'),
              onPressed: () => Navigator.of(context).pop(<int>{..._selected}),
              child: const Text(AppTexts.settingsOffsetsSave),
            ),
          ),
        ],
      ),
    );
  }
}
