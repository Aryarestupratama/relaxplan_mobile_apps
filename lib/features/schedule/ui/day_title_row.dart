import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/schedule/ui/schedule_labels.dart';

/// Judul hari terpilih pada Jadwal (mis. "Senin, 7 Desember") dengan tombol
/// "Hari ini" bila hari terpilih bukan hari ini.
class DayTitleRow extends StatelessWidget {
  const DayTitleRow({
    super.key,
    required this.selected,
    required this.showToday,
    required this.onToday,
    required this.todayKey,
    this.countLabel,
  });

  /// Jumlah tugas hari itu di kanan judul (mockup 14), mis. "4 tugas".
  final String? countLabel;

  final DateTime selected;
  final bool showToday;
  final VoidCallback onToday;

  /// Kunci tombol "Hari ini" (dibedakan per tampilan).
  final Key todayKey;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final String? count = countLabel;

    // Wrap: pada teks 200% tombol turun ke baris berikutnya.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        0,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              ScheduleLabels.dayHeading(selected),
              style: context.rbText.h3,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (count != null) Text(count, style: context.rbText.caption),
              if (showToday)
                TextButton(
                  key: todayKey,
                  onPressed: onToday,
                  child: const Text(AppTexts.today),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
