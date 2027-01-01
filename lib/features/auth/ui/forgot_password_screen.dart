import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/state/auth_validation.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/ui/auth_errors.dart';
import 'package:relaxplan/features/auth/ui/auth_page.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Lupa kata sandi (SCR-P05, FR-P001). Aplikasi hanya meminta tautan;
/// kata sandi baru dibuat di halaman web yang dibuka dari email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();
  String? _emailError;
  String? _message;
  bool _submitting = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final String? emailError = AuthValidator.email(_email.text);
    if (emailError != null) {
      setState(() {
        _emailError = emailError;
        _message = null;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _emailError = null;
      _message = null;
    });
    final ApiException? error = await ref
        .read(sessionControllerProvider.notifier)
        .forgotPassword(_email.text);
    if (!mounted) {
      return;
    }
    setState(() {
      _submitting = false;
      if (error == null) {
        _sent = true;
      } else {
        _emailError = AuthErrors.field(error, 'email');
        _message = AuthErrors.general(error, const <String>['email']);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final String? message = _message;

    if (_sent) {
      return AuthPage(
        title: AppTexts.forgotSentTitle,
        children: <Widget>[
          SurfaceCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LandIn(
                  child: Icon(
                    RbIcons.mailCheck,
                    size: RbSize.icon,
                    color: colors.primary,
                  ),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: Text(AppTexts.forgotSentBody, style: text.body),
                ),
              ],
            ),
          ),
          SizedBox(height: space.xl),
          TapShrink(
            child: FilledButton(
              key: const Key('forgot_back_button'),
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text(AppTexts.backToSignIn),
            ),
          ),
        ],
      );
    }

    return AuthPage(
      title: AppTexts.forgotTitle,
      subtitle: AppTexts.forgotSubtitle,
      children: <Widget>[
        if (message != null) ...<Widget>[
          ErrorAlert(icon: RbIcons.errorField, message: message),
          SizedBox(height: space.lg),
        ],
        InputField(
          label: AppTexts.emailLabel,
          hint: AppTexts.emailHint,
          controller: _email,
          errorText: _emailError,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: space.xl),
        TapShrink(
          child: FilledButton(
            key: const Key('forgot_send_button'),
            onPressed: _submitting ? null : _submit,
            child: Text(
              _submitting ? AppTexts.processing : AppTexts.forgotSend,
            ),
          ),
        ),
      ],
    );
  }
}
