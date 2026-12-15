import 'dart:async';

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Status yang tampil di daftar Beranda secara bawaan: Belum dan
/// Dikerjakan (mockup 8b).
const Set<int> defaultHomeStatuses = <int>{
  TaskStatus.todo,
  TaskStatus.doing,
};

/// Tombol titik tiga bulat di samping kolom cari; membuka menu "Tampilkan
/// tugas" (mockup 8b). Pilihan baru berlaku setelah "Terapkan".
class HomeStatusFilterButton extends StatelessWidget {
  const HomeStatusFilterButton({
    super.key,
    required this.selected,
    required this.counts,
    required this.onApplied,
  });

  final Set<int> selected;

  /// Jumlah tugas per status (kunci: [TaskStatus]).
  final Map<int, int> counts;
  final ValueChanged<Set<int>> onApplied;

  Future<void> _open(BuildContext context) async {
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Rect anchor = box.localToGlobal(Offset.zero) & box.size;
    final Set<int>? result = await showDialog<Set<int>>(
      context: context,
      barrierColor: context.rbColors.primary.withValues(alpha: 0.2),
      builder: (BuildContext dialogContext) => _FilterMenu(
        anchor: anchor,
        initial: selected,
        counts: counts,
      ),
    );
    if (result != null) {
      onApplied(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      button: true,
      label: AppTexts.homeFilterOpen,
      excludeSemantics: true,
      onTap: () => unawaited(_open(context)),
      child: Material(
        color: colors.card,
        shape: CircleBorder(
          side: BorderSide(color: colors.border, width: RbSize.borderWidth),
        ),
        child: InkWell(
          key: const Key('home_status_filter_button'),
          customBorder: const CircleBorder(),
          onTap: () => unawaited(_open(context)),
          child: SizedBox(
            width: RbSize.touchTarget,
            height: RbSize.touchTarget,
            child: Icon(
              RbIcons.more,
              size: RbSize.iconSmall,
              color: colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterMenu extends StatefulWidget {
  const _FilterMenu({
    required this.anchor,
    required this.initial,
    required this.counts,
  });

  final Rect anchor;
  final Set<int> initial;
  final Map<int, int> counts;

  @override
  State<_FilterMenu> createState() => _FilterMenuState();
}

class _FilterMenuState extends State<_FilterMenu> {
  static const List<int> _order = <int>[
    TaskStatus.todo,
    TaskStatus.doing,
    TaskStatus.done,
  ];

  late final Set<int> _picked = <int>{...widget.initial};

  String _label(int status) {
    switch (status) {
      case TaskStatus.doing:
        return AppTexts.statusDoing;
      case TaskStatus.done:
        return AppTexts.statusDone;
      default:
        return AppTexts.statusTodo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Size screen = MediaQuery.sizeOf(context);
    final bool all = _picked.length == _order.length;
    final bool none = _picked.isEmpty;

    return Stack(
      children: <Widget>[
        Positioned(
          top: widget.anchor.bottom + space.xs,
          right: screen.width - widget.anchor.right,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: RbSize.filterMenuWidth,
              maxHeight: screen.height - widget.anchor.bottom - space.xl,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: RbRadius.card,
                boxShadow: RbShadow.card(colors),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(space.md),
                  child: SizedBox(
                    width: RbSize.filterMenuWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(
                            AppTexts.homeFilterTitle,
                            style: text.caption,
                          ),
                        ),
                        _Row(
                          key: const Key('home_filter_all'),
                          label: AppTexts.homeFilterAll,
                          value: all ? true : (none ? false : null),
                          tristate: true,
                          onChanged: () => setState(() {
                            if (all) {
                              _picked.clear();
                            } else {
                              _picked.addAll(_order);
                            }
                          }),
                        ),
                        for (final int status in _order)
                          _Row(
                            key: Key('home_filter_$status'),
                            label: _label(status),
                            count: widget.counts[status] ?? 0,
                            value: _picked.contains(status),
                            onChanged: () => setState(() {
                              if (!_picked.add(status)) {
                                _picked.remove(status);
                              }
                            }),
                          ),
                        Center(
                          child: TextButton(
                            key: const Key('home_filter_apply'),
                            // Tanpa status terpilih daftar pasti kosong.
                            onPressed: none
                                ? null
                                : () => Navigator.of(
                                    context,
                                  ).pop(<int>{..._picked}),
                            child: const Text(AppTexts.homeFilterApply),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.count,
    this.tristate = false,
  });

  final String label;
  final bool? value;
  final bool tristate;
  final int? count;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;
    final int? n = count;

    return Semantics(
      container: true,
      label: n == null ? label : '$label, $n',
      checked: value ?? false,
      mixed: value == null,
      excludeSemantics: true,
      onTap: onChanged,
      child: InkWell(
        onTap: onChanged,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Row(
            children: <Widget>[
              ExcludeFocus(
                child: IgnorePointer(
                  child: Checkbox(
                    tristate: tristate,
                    value: value,
                    onChanged: (_) {},
                  ),
                ),
              ),
              SizedBox(width: space.sm),
              Expanded(child: Text(label, style: text.small)),
              if (n != null) Text('$n', style: text.caption),
            ],
          ),
        ),
      ),
    );
  }
}
