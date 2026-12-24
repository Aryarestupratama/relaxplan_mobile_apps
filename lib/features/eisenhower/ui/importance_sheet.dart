import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Hasil sheet penilaian: jawaban Penting dan Mendesak, atau pilihan
/// "Pakai prioritas biasa" ([useLevels]).
class ImportanceChoice {
  const ImportanceChoice.rated({required this.important, required this.urgent})
    : useLevels = false;

  const ImportanceChoice.useLevels()
    : important = null,
      urgent = null,
      useLevels = true;

  final bool? important;
  final bool? urgent;
  final bool useLevels;
}

/// Sheet "Seberapa pentingnya?" (mockup Penilaian Penting dan Mendesak).
/// Mengembalikan [ImportanceChoice] bila pengguna menekan "Selesai" atau
/// "Pakai prioritas biasa"; null bila ditutup. Penyimpanan dilakukan
/// pemanggil: formulir tugas (TASK-P105); dari halaman Eisenhower sheet ini
/// hanya percobaan dan hasilnya tidak disimpan (OQ-P105).
Future<ImportanceChoice?> showImportanceSheet(
  BuildContext context, {
  bool? initialImportant,
  bool? initialUrgent,
}) {
  return AppBottomSheet.show<ImportanceChoice>(
    context,
    title: AppTexts.importanceTitle,
    builder: (_) => _ImportanceBody(
      initialImportant: initialImportant ?? true,
      initialUrgent: initialUrgent ?? true,
    ),
  );
}

class _ImportanceBody extends StatefulWidget {
  const _ImportanceBody({
    required this.initialImportant,
    required this.initialUrgent,
  });

  final bool initialImportant;
  final bool initialUrgent;

  @override
  State<_ImportanceBody> createState() => _ImportanceBodyState();
}

class _ImportanceBodyState extends State<_ImportanceBody> {
  late bool _important = widget.initialImportant;
  late bool _urgent = widget.initialUrgent;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final Quadrant q = quadrantFrom(important: _important, urgent: _urgent);

    Widget choice(
      Key key,
      IconData icon,
      String title,
      bool selected,
      VoidCallback onTap,
    ) => Expanded(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        selected: selected,
        child: SurfaceCard(
          key: key,
          color: selected ? colors.softLavender : null,
          borderColor: selected ? colors.primary : colors.hairline,
          padding: EdgeInsets.symmetric(
            horizontal: space.sm,
            vertical: space.md,
          ),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: RbSize.iconSmall, color: colors.primary),
              SizedBox(width: space.sm),
              Flexible(
                child: Text(
                  title,
                  style: text.small.copyWith(
                    color: colors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selected) ...<Widget>[
                SizedBox(width: space.xs),
                const Icon(RbIcons.check, size: RbSize.iconStatus),
              ],
            ],
          ),
        ),
      ),
    );

    Widget question(String label, List<Widget> options) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            label,
            style: text.small.copyWith(
              color: colors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: space.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              options[0],
              SizedBox(width: space.sm),
              options[1],
            ],
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(AppTexts.importanceIntro, style: text.small),
          SizedBox(height: space.lg),
          question(AppTexts.importanceQ1, <Widget>[
            choice(
              const Key('important_yes'),
              RbIcons.flag,
              AppTexts.importanceYes,
              _important,
              () => setState(() => _important = true),
            ),
            choice(
              const Key('important_no'),
              RbIcons.radioOff,
              AppTexts.importanceNo,
              !_important,
              () => setState(() => _important = false),
            ),
          ]),
          SizedBox(height: space.lg),
          question(AppTexts.importanceQ2, <Widget>[
            choice(
              const Key('urgent_yes'),
              RbIcons.clock,
              AppTexts.urgentYes,
              _urgent,
              () => setState(() => _urgent = true),
            ),
            choice(
              const Key('urgent_no'),
              RbIcons.calendar,
              AppTexts.urgentNo,
              !_urgent,
              () => setState(() => _urgent = false),
            ),
          ]),
          SizedBox(height: space.lg),
          Divider(color: colors.hairline),
          Semantics(
            key: const Key('importance_result'),
            liveRegion: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(AppTexts.importanceResultLead, style: text.caption),
                SizedBox(height: space.sm),
                Row(
                  children: <Widget>[
                    Container(
                      padding: EdgeInsets.all(space.sm),
                      decoration: BoxDecoration(
                        color: colors.softLavender,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        quadrantIcon(q),
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                    ),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Text(
                        quadrantName(q),
                        style: text.h3.copyWith(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                Padding(
                  // Sejajar dengan nama kuadran (ikon + jarak).
                  padding: EdgeInsets.only(
                    left: RbSize.iconSmall + space.sm * 2 + space.md,
                    top: space.xs,
                  ),
                  child: Text('${quadrantHint(q)}.', style: text.small),
                ),
              ],
            ),
          ),
          Divider(color: colors.hairline),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('importance_use_levels'),
              onPressed: () =>
                  Navigator.of(context).pop(const ImportanceChoice.useLevels()),
              child: const Text(AppTexts.importanceUseLevels),
            ),
          ),
          SizedBox(height: space.lg),
          FilledButton(
            key: const Key('importance_done'),
            onPressed: () => Navigator.of(context).pop(
              ImportanceChoice.rated(important: _important, urgent: _urgent),
            ),
            child: const Text(AppTexts.importanceDone),
          ),
        ],
      ),
    );
  }
}
