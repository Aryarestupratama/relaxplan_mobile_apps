import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Sheet "Seberapa pentingnya?" (mockup Penilaian Penting dan Mendesak).
/// Hanya tampilan: jawaban belum disimpan ke tugas (OQ-P105).
Future<void> showImportanceSheet(BuildContext context) {
  return AppBottomSheet.show<void>(
    context,
    title: AppTexts.importanceTitle,
    builder: (_) => const _ImportanceBody(),
  );
}

class _ImportanceBody extends StatefulWidget {
  const _ImportanceBody();

  @override
  State<_ImportanceBody> createState() => _ImportanceBodyState();
}

class _ImportanceBodyState extends State<_ImportanceBody> {
  bool _important = true;
  bool _urgent = true;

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
      String hint,
      bool selected,
      VoidCallback onTap,
    ) => Expanded(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        selected: selected,
        child: SurfaceCard(
          key: key,
          color: selected ? colors.softLavender : null,
          borderColor: selected ? colors.primary : null,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(icon, color: colors.primary),
                  const Spacer(),
                  if (selected)
                    const Icon(RbIcons.ruleMet, size: RbSize.iconSmall),
                ],
              ),
              Text(title, style: text.h3),
              Text(hint, style: text.small),
            ],
          ),
        ),
      ),
    );

    Widget question(String label, List<Widget> options) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(header: true, child: Text(label, style: text.h3)),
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
              AppTexts.importanceYesHint,
              _important,
              () => setState(() => _important = true),
            ),
            choice(
              const Key('important_no'),
              RbIcons.radioOff,
              AppTexts.importanceNo,
              AppTexts.importanceNoHint,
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
              AppTexts.urgentYesHint,
              _urgent,
              () => setState(() => _urgent = true),
            ),
            choice(
              const Key('urgent_no'),
              RbIcons.calendar,
              AppTexts.urgentNo,
              AppTexts.urgentNoHint,
              !_urgent,
              () => setState(() => _urgent = false),
            ),
          ]),
          SizedBox(height: space.lg),
          Semantics(
            liveRegion: true,
            container: true,
            child: SurfaceCard(
              key: const Key('importance_result'),
              color: colors.softPeach,
              child: Row(
                children: <Widget>[
                  Icon(quadrantIcon(q), color: colors.primary),
                  SizedBox(width: space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(AppTexts.importanceResultLead, style: text.small),
                        Text(quadrantName(q), style: text.h3),
                        Text(quadrantHint(q), style: text.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: space.md),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text(AppTexts.importanceUseLevels),
            ),
          ),
          Text(AppTexts.importanceNote, style: text.small),
          SizedBox(height: space.lg),
          FilledButton(
            key: const Key('importance_done'),
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text(AppTexts.importanceDone),
          ),
        ],
      ),
    );
  }
}
