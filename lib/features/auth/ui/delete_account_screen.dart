import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/state/auth_validation.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/ui/auth_errors.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/password_field.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Dialog Hapus akun (mockup 42, SCR-P20, FR-P003, API-M017). Tombol baru aktif setelah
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

    // Saat menghapus, dialog tidak bisa ditutup.
    return PopScope(
      canPop: !_submitting,
      child: Dialog(
        backgroundColor: colors.card,
        // Elevasi 0 agar Material 3 tidak menambah tint pada latar putih.
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: RbRadius.panel),
        insetPadding: EdgeInsets.all(space.lg),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(space.lg),
          child: SoftFields(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(AppTexts.deleteAccountTitle, style: text.h3),
                ),
                SizedBox(height: space.sm),
                Text(
                  AppTexts.deleteAccountBody,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
                SizedBox(height: space.lg),
                if (message != null) ...<Widget>[
                  ErrorAlert(icon: RbIcons.errorField, message: message),
                  SizedBox(height: space.lg),
                ],
                InputField(
                  key: const Key('delete_confirm_field'),
                  label: AppTexts.deleteAccountConfirmLabel,
                  hint: AppConstants.deleteAccountConfirmWord,
                  controller: _confirm,
                  filled: true,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: space.lg),
                PasswordField(
                  key: const Key('delete_password_field'),
                  controller: _password,
                  filled: true,
                  errorText: _passwordError,
                  textInputAction: TextInputAction.done,
                  autofillHints: const <String>[AutofillHints.password],
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
                SizedBox(height: space.xl),
                TapShrink(
                  child: FilledButton(
                    key: const Key('delete_cancel_button'),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).maybePop(),
                    child: const Text(AppTexts.cancel),
                  ),
                ),
                SizedBox(height: space.sm),
                TapShrink(
                  child: OutlinedButton(
                    key: const Key('delete_account_button'),
                    style:
                        OutlinedButton.styleFrom(
                          foregroundColor: colors.danger,
                          disabledForegroundColor: colors.danger.withValues(
                            alpha: 0.6,
                          ),
                          minimumSize: const Size.fromHeight(
                            RbSize.touchTarget,
                          ),
                        ).copyWith(
                          side: WidgetStateProperty.resolveWith(
                            (states) => BorderSide(
                              color: colors.danger.withValues(
                                alpha: states.contains(WidgetState.disabled)
                                    ? 0.3
                                    : 0.6,
                              ),
                            ),
                          ),
                        ),
                    onPressed: (_ready && !_submitting) ? _submit : null,
                    child: Text(
                      _submitting
                          ? AppTexts.processing
                          : AppTexts.deleteAccountAction,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
