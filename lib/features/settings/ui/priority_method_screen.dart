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
          color: selected ? colors.softLavender : Colors.transparent,
          borderRadius: RbRadius.card,
          child: InkWell(
            borderRadius: RbRadius.card,
            onTap: () => setState(() => _choice = value),
            child: Padding(
              padding: EdgeInsets.all(space.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: text.h3.copyWith(fontSize: 16)),
                        SizedBox(height: space.xs),
                        detail,
                      ],
                    ),
                  ),
                  if (selected) ...<Widget>[
                    SizedBox(width: space.sm),
                    Icon(RbIcons.check, color: colors.primary),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget level(int priority, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          RbIcons.flagFilled,
          size: RbSize.iconStatus,
          color: colors.priorityStrip(priority),
        ),
        SizedBox(width: space.xs),
        Text(label, style: text.small),
      ],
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
                    detail: Wrap(
                      spacing: space.md,
                      children: <Widget>[
                        level(TaskPriority.high, AppTexts.priorityHigh),
                        level(TaskPriority.medium, AppTexts.priorityMedium),
                        level(TaskPriority.low, AppTexts.priorityLow),
                      ],
                    ),
                  ),
                  SizedBox(height: space.sm),
                  option(
                    key: const Key('priority_method_matrix'),
                    value: true,
                    title: AppTexts.priorityMethodMatrix,
                    detail: Text(
                      AppTexts.priorityMethodMatrixHint,
                      style: text.small,
                    ),
                  ),
                  Divider(color: colors.hairline),
                  SizedBox(height: space.sm),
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
            Divider(height: 1, color: colors.hairline),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: FilledButton(
                key: const Key('priority_method_save'),
                onPressed: _saving ? null : _save,
                child: const Text(AppTexts.priorityMethodSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
