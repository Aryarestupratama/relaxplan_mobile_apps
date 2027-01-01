import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Cara menilai prioritas (FR-P040a, TASK-P132). Pilihan awal dari
/// `settings.priority_method`; Simpan menyimpannya dan menyinkronkannya.
/// Mengganti cara tidak menghapus penilaian maupun mengubah prioritas tugas.
class PriorityMethodScreen extends ConsumerStatefulWidget {
  const PriorityMethodScreen({super.key});

  @override
  ConsumerState<PriorityMethodScreen> createState() =>
      _PriorityMethodScreenState();
}

class _PriorityMethodScreenState extends ConsumerState<PriorityMethodScreen> {
  /// Pilihan pengguna; null selama belum menyentuh, lalu mengikuti pengaturan
  /// (yang bisa terbaca belakangan dari basis data).
  bool? _choice;
  bool _saving = false;

  bool _isMatrix(SettingsRow? settings) {
    return _choice ??
        (settings?.priorityMethod == SettingsChoices.priorityMatrix);
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final bool matrix = _isMatrix(ref.read(settingsProvider).value);
    setState(() => _saving = true);
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setPriorityMethod(
          matrix
              ? SettingsChoices.priorityMatrix
              : SettingsChoices.priorityLevel,
        );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    if (!ok) {
      Snack.show(context, AppTexts.settingsSaveFailed);
      return;
    }
    // Eisenhower dibuka oleh pemanggil (Pilih tampilan atau Tampilan Jadwal,
    // lewat `ensureMatrixMethod`), bukan oleh layar ini.
    unawaited(Navigator.of(context).maybePop());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final bool matrix = _isMatrix(ref.watch(settingsProvider).value);

    Widget option({
      required Key key,
      required bool value,
      required String title,
      required Widget detail,
    }) {
      final bool selected = matrix == value;
      return Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        selected: selected,
        child: Material(
          key: key,
          color: selected ? colors.soft : colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: RbRadius.group,
            side: BorderSide(
              color: selected ? colors.primary : colors.hairline,
            ),
          ),
          child: InkWell(
            borderRadius: RbRadius.group,
            onTap: () => setState(() => _choice = value),
            child: Padding(
              padding: EdgeInsets.all(space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: text.h3.copyWith(fontSize: 16)),
                        SizedBox(height: space.sm),
                        detail,
                      ],
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Container(
                    width: RbSize.checkbox,
                    height: RbSize.checkbox,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.primary : colors.card,
                      border: Border.all(
                        color: selected ? colors.primary : colors.inputBorder,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            RbIcons.check,
                            size: RbSize.iconStatus,
                            color: colors.onPrimary,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget level(int priority, String label) => Container(
      padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.xs),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: RbRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            RbIcons.flagFilled,
            size: RbSize.iconStatus,
            color: colors.priorityStrip(priority),
          ),
          SizedBox(width: space.xs),
          Text(label, style: text.caption.copyWith(color: colors.text)),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: colors.surfaceAlt,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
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
                    child: Text(AppTexts.priorityMethodTitle, style: text.h2),
                  ),
                  SizedBox(height: space.sm),
                  Text(AppTexts.priorityMethodIntro, style: text.small),
                  SizedBox(height: space.lg),
                  option(
                    key: const Key('priority_method_level'),
                    value: false,
                    title: AppTexts.priorityMethodLevel,
                    detail: Wrap(
                      spacing: space.sm,
                      runSpacing: space.sm,
                      children: <Widget>[
                        level(TaskPriority.high, AppTexts.priorityHigh),
                        level(TaskPriority.medium, AppTexts.priorityMedium),
                        level(TaskPriority.low, AppTexts.priorityLow),
                      ],
                    ),
                  ),
                  SizedBox(height: space.md),
                  option(
                    key: const Key('priority_method_matrix'),
                    value: true,
                    title: AppTexts.priorityMethodMatrix,
                    detail: Text(
                      AppTexts.priorityMethodMatrixHint,
                      style: text.small,
                    ),
                  ),
                  SizedBox(height: space.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(RbIcons.info, size: RbSize.iconStatus),
                      SizedBox(width: space.sm),
                      Expanded(
                        child: Text(
                          AppTexts.priorityMethodNote,
                          style: text.small,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ColoredBox(
              color: colors.card,
              child: Padding(
                padding: EdgeInsets.all(space.screenPadding),
                child: TapShrink(
                  child: FilledButton(
                    key: const Key('priority_method_save'),
                    onPressed: _saving ? null : _save,
                    child: const Text(AppTexts.priorityMethodSave),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
