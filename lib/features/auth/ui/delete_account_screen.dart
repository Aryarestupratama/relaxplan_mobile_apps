import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/auth/state/auth_validation.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/ui/auth_errors.dart';
import 'package:relaxplan/features/auth/ui/auth_page.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/password_field.dart';

/// Hapus akun (SCR-P20, FR-P003, API-M017). Tombol baru aktif setelah
/// pengguna mengetik kata konfirmasi dan mengisi kata sandi; server tetap
/// memeriksa kata sandinya (RULE-P023). Setelah berhasil, router membawa
/// pengguna ke Masuk dengan pesan "Akunmu sudah dihapus.".
///
/// Tersedia juga untuk akun yang emailnya belum terverifikasi.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  static const List<String> _passwordField = <String>['password'];

  final TextEditingController _confirm = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _passwordError;
  String? _message;
  bool _submitting = false;

  @override
  void dispose() {
    _confirm.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _ready =>
      AuthValidator.isDeleteConfirmed(_confirm.text) &&
      _password.text.isNotEmpty;

  Future<void> _submit() async {
    if (_submitting || !_ready) {
      return;
    }
    setState(() {
      _submitting = true;
      _passwordError = null;
      _message = null;
    });
    final ApiException? error = await ref
        .read(sessionControllerProvider.notifier)
        .deleteAccount(password: _password.text);
    if (!mounted || error == null) {
      // Berhasil: router mengalihkan layar ini ke Masuk.
      return;
    }
    setState(() {
      _submitting = false;
      _passwordError = AuthErrors.field(error, 'password');
      _message =
          AuthErrors.field(error, 'account') ??
          AuthErrors.general(error, _passwordField);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? message = _message;

    return AuthPage(
      title: AppTexts.deleteAccountTitle,
      children: <Widget>[
        Text(AppTexts.deleteAccountBody, style: text.body),
        SizedBox(height: space.sm),
        Text(AppTexts.deleteAccountOnline, style: text.small),
        SizedBox(height: space.xl),
        if (message != null) ...<Widget>[
          ErrorAlert(icon: RbIcons.errorField, message: message),
          SizedBox(height: space.lg),
        ],
        InputField(
          key: const Key('delete_confirm_field'),
          label: AppTexts.deleteAccountConfirmLabel,
          hint: AppConstants.deleteAccountConfirmWord,
          controller: _confirm,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: space.lg),
        PasswordField(
          key: const Key('delete_password_field'),
          controller: _password,
          errorText: _passwordError,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.password],
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: space.xl),
        FilledButton(
          key: const Key('delete_account_button'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.danger,
            foregroundColor: colors.onPrimary,
          ),
          onPressed: (_ready && !_submitting) ? _submit : null,
          child: Text(
            _submitting ? AppTexts.processing : AppTexts.deleteAccountAction,
          ),
        ),
        SizedBox(height: space.sm),
        TextButton(
          key: const Key('delete_cancel_button'),
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).maybePop(),
          child: const Text(AppTexts.cancel),
        ),
      ],
    );
  }
}
