import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Cara menilai prioritas (FR-P040). Hanya tampilan: Eisenhower adalah fitur
/// Fase 4 (OQ-P74), jadi pilihan tidak disimpan.
class PriorityMethodScreen extends StatefulWidget {
  const PriorityMethodScreen({super.key});

  @override
  State<PriorityMethodScreen> createState() => _PriorityMethodScreenState();
}

class _PriorityMethodScreenState extends State<PriorityMethodScreen> {
  bool _matrix = false;

  void _save() {
    // "Biasa" adalah perilaku saat ini, jadi cukup kembali.
    if (_matrix) {
      // Pilihan belum disimpan (OQ-P74); hanya membuka pratinjau tampilan.
      context.push(AppRoutes.eisenhower);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;

    Widget option({
      required Key key,
      required bool value,
      required String title,
      required String hint,
      required Widget preview,
    }) {
      final bool selected = _matrix == value;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        selected: selected,
        child: SurfaceCard(
          key: key,
          color: selected ? colors.softLavender : null,
          borderColor: selected ? colors.primary : null,
          onTap: () => setState(() => _matrix = value),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: text.h3),
                        Text(hint, style: text.small),
                      ],
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Icon(
                    selected ? RbIcons.ruleMet : RbIcons.radioOff,
                    color: selected ? colors.primary : colors.textMuted,
                  ),
                ],
              ),
              SizedBox(height: space.md),
              preview,
            ],
          ),
        ),
      );
    }

    Widget level(int priority, String label) => Padding(
      padding: EdgeInsets.symmetric(vertical: space.sm / 2),
      child: Row(
        children: <Widget>[
          Container(
            width: space.sm,
            height: space.lg,
            decoration: BoxDecoration(
              color: colors.priorityStrip(priority),
              borderRadius: BorderRadius.circular(space.sm),
            ),
          ),
          SizedBox(width: space.sm),
          Expanded(child: Text(label, style: text.small)),
        ],
      ),
    );

    Widget quadrant(IconData icon, String label, Color color) => Expanded(
      child: Container(
        padding: EdgeInsets.all(space.md),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(space.sm),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: RbSize.iconSmall, color: colors.primary),
            SizedBox(width: space.sm),
            Expanded(child: Text(label, style: text.small)),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(AppTexts.priorityMethodTitle, style: text.h1),
                  ),
                  SizedBox(height: space.sm),
                  Text(AppTexts.priorityMethodIntro, style: text.small),
                  SizedBox(height: space.lg),
                  option(
                    key: const Key('priority_method_level'),
                    value: false,
                    title: AppTexts.priorityMethodLevel,
                    hint: AppTexts.priorityMethodLevelHint,
                    preview: SurfaceCard(
                      child: Column(
                        children: <Widget>[
                          level(1, AppTexts.priorityHigh),
                          level(2, AppTexts.priorityMedium),
                          level(3, AppTexts.priorityLow),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: space.cardGap),
                  option(
                    key: const Key('priority_method_matrix'),
                    value: true,
                    title: AppTexts.priorityMethodMatrix,
                    hint: AppTexts.priorityMethodMatrixHint,
                    preview: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            quadrant(
                              RbIcons.quadrantDo,
                              AppTexts.quadrantDo,
                              colors.softPeach,
                            ),
                            SizedBox(width: space.sm),
                            quadrant(
                              RbIcons.calendar,
                              AppTexts.quadrantSchedule,
                              colors.softLavender,
                            ),
                          ],
                        ),
                        SizedBox(height: space.sm),
                        Row(
                          children: <Widget>[
                            quadrant(
                              RbIcons.quadrantQuick,
                              AppTexts.quadrantQuick,
                              colors.softSky,
                            ),
                            SizedBox(width: space.sm),
                            quadrant(
                              RbIcons.quadrantReduce,
                              AppTexts.quadrantReduce,
                              colors.card,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: space.lg),
                  SurfaceCard(
                    color: colors.surfaceAlt,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(RbIcons.info, size: RbSize.iconSmall),
                        SizedBox(width: space.sm),
                        Expanded(
                          child: Text(
                            AppTexts.priorityMethodNote,
                            style: text.small,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: FilledButton(
                key: const Key('priority_method_save'),
                onPressed: _save,
                child: const Text(AppTexts.priorityMethodSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
