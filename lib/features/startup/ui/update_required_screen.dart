import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/startup/state/update_gate_controller.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// SCR-P22 "Perbarui aplikasi". Menutup seluruh aplikasi; data lokal tidak
/// disentuh.
class UpdateRequiredScreen extends ConsumerStatefulWidget {
  const UpdateRequiredScreen({super.key});

  @override
  ConsumerState<UpdateRequiredScreen> createState() =>
      _UpdateRequiredScreenState();
}

class _UpdateRequiredScreenState extends ConsumerState<UpdateRequiredScreen> {
  bool _checking = false;
  bool _stillRequired = false;

  Future<void> _checkAgain() async {
    setState(() {
      _checking = true;
      _stillRequired = false;
    });
    final bool required = await ref.read(updateGateProvider.notifier).check();
    // Bila sudah tidak wajib, layar ini sudah diganti oleh gerbangnya.
    if (!mounted) {
      return;
    }
    setState(() {
      _checking = false;
      _stillRequired = required;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const EmptyState(
                  icon: RbIcons.update,
                  title: AppTexts.updateTitle,
                  message: AppTexts.updateMessage,
                ),
                TapShrink(
                  child: FilledButton(
                    key: const Key('update_check_again'),
                    onPressed: _checking ? null : _checkAgain,
                    child: Text(
                      _checking
                          ? AppTexts.processing
                          : AppTexts.updateCheckAgain,
                    ),
                  ),
                ),
                if (_stillRequired) ...<Widget>[
                  SizedBox(height: space.md),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      AppTexts.updateStillRequired,
                      style: text.small,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
