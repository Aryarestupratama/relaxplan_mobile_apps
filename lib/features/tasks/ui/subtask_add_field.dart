import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/tasks/state/subtask_actions.dart';
import 'package:relaxplan/features/tasks/state/subtask_validation.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Isian dan tombol untuk menambah subtugas ke [taskId]. Galat tampil di
/// bawah isian dengan nada ramah; nama yang diketik tidak hilang bila gagal.
class SubtaskAddField extends ConsumerStatefulWidget {
  const SubtaskAddField({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<SubtaskAddField> createState() => _SubtaskAddFieldState();
}

class _SubtaskAddFieldState extends ConsumerState<SubtaskAddField> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String? invalid = SubtaskValidator.validate(_controller.text);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });

    final SubtaskAddResult result = await ref
        .read(subtaskActionsProvider)
        .add(widget.taskId, _controller.text);
    if (!mounted) {
      return;
    }
    final String? error = switch (result) {
      SubtaskAddResult.added => null,
      SubtaskAddResult.limitReached => AppTexts.subtaskLimitReached(
        AppConstants.fallbackSubtasksMax,
      ),
      SubtaskAddResult.failed => AppTexts.errorGeneric,
    };
    if (error == null) {
      _controller.clear();
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        InputField(
          key: const Key('subtask_add_field'),
          label: AppTexts.addSubtask,
          hint: AppTexts.addSubtaskHint,
          controller: _controller,
          errorText: _error,
          textInputAction: TextInputAction.done,
        ),
        SizedBox(height: context.rbSpace.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TapShrink(
            child: FilledButton(
              key: const Key('subtask_add_button'),
              onPressed: _busy ? null : _submit,
              child: Text(
                _busy ? AppTexts.processing : AppTexts.addSubtaskButton,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
