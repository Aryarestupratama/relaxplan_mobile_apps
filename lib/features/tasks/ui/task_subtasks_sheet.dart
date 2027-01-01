import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/state/subtask_validation.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';

/// Sub-sheet Subtugas untuk tugas baru: daftar yang bisa diseret
/// urutannya dan dihapus, lalu isian tambah di bawahnya. Mengembalikan daftar terakhir. Isian yang
/// belum ditekan tambah ikut dimasukkan saat "Selesai"; bila tidak sah,
/// sheet tetap terbuka dengan galatnya.
Future<List<String>?> showTaskSubtasksSheet(
  BuildContext context, {
  required List<String> initial,
}) {
  return showTaskSubSheet<List<String>>(
    context,
    builder: (_) => _TaskSubtasksSheet(initial: initial),
  );
}

class _TaskSubtasksSheet extends StatefulWidget {
  const _TaskSubtasksSheet({required this.initial});

  final List<String> initial;

  @override
  State<_TaskSubtasksSheet> createState() => _TaskSubtasksSheetState();
}

class _TaskSubtasksSheetState extends State<_TaskSubtasksSheet> {
  final TextEditingController _field = TextEditingController();
  late List<_Item> _items;
  int _nextId = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _items = <_Item>[
      for (final String title in widget.initial) _Item(_nextId++, title),
    ];
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  /// False bila isiannya tidak sah atau batas tercapai (galat tampil).
  bool _stage() {
    final String? invalid = SubtaskValidator.validate(_field.text);
    if (invalid != null) {
      setState(() => _error = invalid);
      return false;
    }
    if (_items.length >= AppConstants.fallbackSubtasksMax) {
      setState(
        () => _error = AppTexts.subtaskLimitReached(
          AppConstants.fallbackSubtasksMax,
        ),
      );
      return false;
    }
    setState(() {
      _items = <_Item>[..._items, _Item(_nextId++, _field.text.trim())];
      _field.clear();
      _error = null;
    });
    return true;
  }

  void _done() {
    if (_field.text.trim().isNotEmpty && !_stage()) {
      return;
    }
    Navigator.of(context).pop(<String>[for (final _Item i in _items) i.title]);
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final List<_Item> next = List<_Item>.of(_items);
      next.insert(newIndex, next.removeAt(oldIndex));
      _items = next;
    });
  }

  OutlineInputBorder _fieldBorder(Color color) => OutlineInputBorder(
    borderRadius: RbRadius.card,
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return TaskSubSheetScaffold(
      title: AppTexts.subtasksTitle,
      onDone: _done,
      backKey: const Key('task_subtasks_back'),
      doneKey: const Key('task_subtasks_done'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: _reorder,
            children: <Widget>[
              for (int i = 0; i < _items.length; i++)
                Padding(
                  key: ValueKey<int>(_items[i].id),
                  padding: EdgeInsets.only(bottom: space.xs / 2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceAlt,
                      borderRadius: BorderRadius.vertical(
                        top: i == 0 ? RbRadius.card.topLeft : Radius.zero,
                        bottom: i == _items.length - 1
                            ? RbRadius.card.bottomLeft
                            : Radius.zero,
                      ),
                    ),
                    child: Row(
                      key: Key('task_subtask_item_$i'),
                      children: <Widget>[
                        ReorderableDragStartListener(
                          index: i,
                          child: Semantics(
                            label: AppTexts.subtaskMoveHandle(_items[i].title),
                            child: SizedBox(
                              width: RbSize.touchTarget,
                              height: RbSize.touchTarget,
                              child: Icon(
                                RbIcons.dragHandle,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _items[i].title,
                            style: text.small.copyWith(color: colors.text),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: AppTexts.deleteSubtask(_items[i].title),
                          constraints: const BoxConstraints(
                            minWidth: RbSize.touchTarget,
                            minHeight: RbSize.touchTarget,
                          ),
                          onPressed: () => setState(() {
                            _items = <_Item>[
                              for (int j = 0; j < _items.length; j++)
                                if (j != i) _items[j],
                            ];
                            _error = null;
                          }),
                          icon: Icon(RbIcons.close, color: colors.primary),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: space.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextField(
                  key: const Key('task_subtask_sheet_field'),
                  controller: _field,
                  autofocus: true,
                  // Papan ketik tetap terbuka untuk subtugas berikutnya.
                  onEditingComplete: () {},
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_error != null) {
                      setState(() => _error = null);
                    }
                  },
                  onSubmitted: (_) => _stage(),
                  decoration: InputDecoration(
                    hintText: AppTexts.addSubtask,
                    errorText: _error,
                    errorMaxLines: 3,
                    filled: true,
                    fillColor: colors.surfaceAlt,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: space.lg,
                      vertical: space.md,
                    ),
                    border: _fieldBorder(Colors.transparent),
                    enabledBorder: _fieldBorder(Colors.transparent),
                    focusedBorder: _fieldBorder(colors.primary),
                    errorBorder: _fieldBorder(colors.danger),
                    focusedErrorBorder: _fieldBorder(colors.danger),
                  ),
                ),
              ),
              SizedBox(width: space.sm),
              IconButton.filled(
                key: const Key('task_subtask_sheet_add'),
                tooltip: AppTexts.subtasksSheetAdd,
                constraints: const BoxConstraints(
                  minWidth: RbSize.touchTarget,
                  minHeight: RbSize.touchTarget,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: colors.soft,
                  foregroundColor: colors.primary,
                ),
                onPressed: _stage,
                icon: const Icon(RbIcons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Item {
  const _Item(this.id, this.title);

  final int id;
  final String title;
}
