import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/auth/state/auth_validation.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/auth/ui/auth_errors.dart';
import 'package:relaxplan/features/auth/ui/auth_page.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/password_field.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Masuk (SCR-P04, FR-P001). Setelah berhasil, router membawa pengguna ke
/// Beranda, atau ke Cek email bila email belum terverifikasi.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _emailError;
  String? _passwordError;
  String? _message;
  bool _submitting = false;
  bool _noticeDismissed = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final String? emailError = AuthValidator.email(_email.text);
    final String? passwordError = AuthValidator.passwordForSignIn(
      _password.text,
    );
    if (emailError != null || passwordError != null) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
        _message = null;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _emailError = null;
      _passwordError = null;
      _message = null;
      _noticeDismissed = true;
    });
    final ApiException? error = await ref
        .read(sessionControllerProvider.notifier)
        .signIn(email: _email.text, password: _password.text);
    if (!mounted || error == null) {
      // Berhasil: router mengalihkan layar ini.
      return;
    }
    setState(() {
      _submitting = false;
      _emailError = AuthErrors.field(error, 'email');
      _passwordError = AuthErrors.field(error, 'password');
      _message = AuthErrors.general(error, const <String>['email', 'password']);
    });
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final SessionState session = ref.watch(sessionControllerProvider);
    final String? notice = (session is SignedOut && !_noticeDismissed)
        ? session.notice
        : null;
    final String? banner = _message ?? notice;

    return AuthPage(
      title: AppTexts.signInTitle,
      subtitle: AppTexts.signInSubtitle,
      showBrand: false,
      hero: true,
      footer: const _SignUpPrompt(),
      children: <Widget>[
        if (banner != null) ...<Widget>[
          ErrorAlert(icon: RbIcons.errorField, message: banner),
          SizedBox(height: space.lg),
        ],
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              InputField(
                label: AppTexts.emailLabel,
                hint: AppTexts.emailHint,
                controller: _email,
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const <String>[AutofillHints.email],
              ),
              SizedBox(height: space.lg),
              PasswordField(
                controller: _password,
                errorText: _passwordError,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: const Key('forgot_password_link'),
            onPressed: () => context.push(AppRoutes.forgotPassword),
            child: const Text(AppTexts.forgotPasswordLink),
          ),
        ),
        SizedBox(height: space.md),
        TapShrink(
          child: FilledButton(
            key: const Key('sign_in_button'),
            onPressed: _submitting ? null : _submit,
            child: Text(
              _submitting ? AppTexts.processing : AppTexts.signInButton,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kalimat dan tautan Daftar di dasar layar Masuk (mockup 6).
class _SignUpPrompt extends StatelessWidget {
  const _SignUpPrompt();

  @override
  Widget build(BuildContext context) {
    // Wrap: pada teks 200% kalimat dan tautan turun ke baris berikutnya.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(AppTexts.noAccountPrompt, style: context.rbText.small),
        TextButton(
          key: const Key('sign_up_link'),
          onPressed: () => context.push(AppRoutes.signUp),
          child: const Text(AppTexts.signUpLink),
        ),
      ],
    );
  }
}
