import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Satu pilihan pada [showTaskChoiceSheet]. [value] boleh null (mis. "Tanpa
/// kategori"), karena hasilnya dikembalikan sebagai pilihannya, bukan nilainya.
class TaskChoice<T> {
  const TaskChoice({
    required this.value,
    required this.label,
    required this.icon,
    this.iconColor,
    this.key,
  });

  final T value;
  final String label;
  final IconData icon;
  final Color? iconColor;
  final Key? key;
}

/// Sheet daftar pilihan tunggal untuk chip Prioritas dan Kategori pada
/// formulir tugas. Mengembalikan null bila ditutup tanpa memilih.
Future<TaskChoice<T>?> showTaskChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<TaskChoice<T>> choices,
  required T selected,
}) {
  return AppBottomSheet.show<TaskChoice<T>>(
    context,
    title: title,
    builder: (sheetContext) {
      final colors = sheetContext.rbColors;
      final text = sheetContext.rbText;
      final space = sheetContext.rbSpace;
      return ListView(
        shrinkWrap: true,
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.sm,
          space.screenPadding,
          space.xl,
        ),
        children: <Widget>[
          for (final TaskChoice<T> choice in choices)
            Semantics(
              button: true,
              selected: choice.value == selected,
              label: choice.label,
              excludeSemantics: true,
              onTap: () => Navigator.of(sheetContext).pop(choice),
              child: InkWell(
                key: choice.key,
                onTap: () => Navigator.of(sheetContext).pop(choice),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: RbSize.touchTarget,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        choice.icon,
                        size: RbSize.iconSmall,
                        color: choice.iconColor ?? colors.primary,
                      ),
                      SizedBox(width: space.sm),
                      Expanded(
                        child: Text(choice.label, style: text.body),
                      ),
                      if (choice.value == selected)
                        Icon(
                          RbIcons.check,
                          size: RbSize.iconSmall,
                          color: colors.primary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
