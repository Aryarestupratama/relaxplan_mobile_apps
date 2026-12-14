import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/ui/focus_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tiga angka ringkasan sesi (mockup 20): waktu fokus, sesi hari ini, dan
/// posisi siklus. Tanpa target dan tanpa perbandingan (RULE-P046).
class FocusSummaryStats extends ConsumerWidget {
  const FocusSummaryStats({super.key, required this.result});

  final FocusResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? today = ref.watch(focusSessionsTodayProvider).value;
    final List<Widget> cards = <Widget>[
      _card(
        context,
        RbIcons.clock,
        FocusLabels.duration(result.actualSeconds),
        AppTexts.focusStatTime,
      ),
      _card(
        context,
        RbIcons.statToday,
        today == null ? '-' : AppTexts.focusStatSessions(today),
        AppTexts.focusStatToday,
      ),
      _card(
        context,
        RbIcons.statCycle,
        '${result.cycle}/${result.cycles}',
        AppTexts.focusStatCycle,
      ),
    ];
    // Teks sistem besar: kartu disusun ke bawah supaya teks tetap utuh.
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: cards,
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.rbSpace.sm,
        children: <Widget>[for (final Widget c in cards) Expanded(child: c)],
      ),
    );
  }

  Widget _card(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final colors = context.rbColors;
    final text = context.rbText;
    return MergeSemantics(
      child: SurfaceCard(
        padding: EdgeInsets.all(context.rbSpace.sm),
        child: Column(
          children: <Widget>[
            Icon(icon, size: RbSize.icon, color: colors.primary),
            SizedBox(height: context.rbSpace.xs),
            Text(value, style: text.h3, textAlign: TextAlign.center),
            Text(
              label,
              style: text.small.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
