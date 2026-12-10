import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/router/app_routes.dart';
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
import 'package:relaxplan/shared/widgets/password_field.dart';

/// Daftar (SCR-P03, FR-P001). Setelah berhasil, router membawa pengguna ke
/// Cek email.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  static const List<String> _fields = <String>[
    'name',
    'email',
    'password',
    'terms',
  ];

  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _termsError;
  String? _message;
  bool _accepted = false;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final String? nameError = AuthValidator.name(_name.text);
    final String? emailError = AuthValidator.email(_email.text);
    final String? passwordError = AuthValidator.passwordForSignUp(
      _password.text,
    );
    final String? termsError = AuthValidator.terms(accepted: _accepted);
    if (nameError != null ||
        emailError != null ||
        passwordError != null ||
        termsError != null) {
      setState(() {
        _nameError = nameError;
        _emailError = emailError;
        _passwordError = passwordError;
        _termsError = termsError;
        _message = null;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _termsError = null;
      _message = null;
    });
    final ApiException? error = await ref
        .read(sessionControllerProvider.notifier)
        .signUp(name: _name.text, email: _email.text, password: _password.text);
    if (!mounted || error == null) {
      // Berhasil: router mengalihkan layar ini ke Cek email.
      return;
    }
    setState(() {
      _submitting = false;
      _nameError = AuthErrors.field(error, 'name');
      _emailError = AuthErrors.field(error, 'email');
      _passwordError = AuthErrors.field(error, 'password');
      _termsError = AuthErrors.field(error, 'terms');
      _message = AuthErrors.general(error, _fields);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? message = _message;
    final String? termsError = _termsError;

    return AuthPage(
      title: AppTexts.signUpTitle,
      subtitle: AppTexts.signUpSubtitle,
      children: <Widget>[
        if (message != null) ...<Widget>[
          ErrorAlert(icon: RbIcons.errorField, message: message),
          SizedBox(height: space.lg),
        ],
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              InputField(
                label: AppTexts.nameLabel,
                hint: AppTexts.nameHint,
                controller: _name,
                errorText: _nameError,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.name],
              ),
              SizedBox(height: space.lg),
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
                autofillHints: const <String>[AutofillHints.newPassword],
              ),
            ],
          ),
        ),
        SizedBox(height: space.md),
        CheckboxListTile(
          key: const Key('terms_checkbox'),
          value: _accepted,
          onChanged: (bool? value) =>
              setState(() => _accepted = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(AppTexts.termsLabel, style: text.small),
        ),
        Wrap(
          spacing: space.sm,
          children: <Widget>[
            TextButton(
              key: const Key('terms_link'),
              onPressed: () => context.push(AppRoutes.terms),
              child: const Text(AppTexts.termsLink),
            ),
            TextButton(
              key: const Key('privacy_link'),
              onPressed: () => context.push(AppRoutes.privacy),
              child: const Text(AppTexts.privacyLink),
            ),
          ],
        ),
        if (termsError != null)
          Semantics(
            liveRegion: true,
            container: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  RbIcons.errorField,
                  size: RbSize.iconSmall,
                  color: colors.danger,
                ),
                SizedBox(width: space.xs),
                Expanded(
                  child: Text(
                    termsError,
                    style: text.small.copyWith(color: colors.danger),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: space.lg),
        FilledButton(
          key: const Key('sign_up_button'),
          onPressed: _submitting ? null : _submit,
          child: Text(
            _submitting ? AppTexts.processing : AppTexts.signUpButton,
          ),
        ),
        SizedBox(height: space.lg),
        // Wrap: pada teks 200% kalimat dan tautan turun ke baris berikutnya.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(AppTexts.haveAccountPrompt, style: text.small),
            TextButton(
              key: const Key('back_to_sign_in_link'),
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text(AppTexts.signInButton),
            ),
          ],
        ),
      ],
    );
  }
}
