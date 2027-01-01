import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_outcome.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/auth/ui/auth_errors.dart';
import 'package:relaxplan/features/auth/ui/auth_page.dart';
import 'package:relaxplan/features/auth/ui/sign_out_flow.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Cek email (SCR-P06). Pengguna membuka tautan verifikasi di emailnya,
/// lalu kembali dan menekan "Saya sudah verifikasi"; aplikasi memeriksanya
/// ke server. Selama belum terverifikasi, hanya layar ini yang tersedia.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  String? _message;
  bool _isError = false;
  bool _busy = false;

  Future<void> _check() async {
    await _run(
      () => ref.read(sessionControllerProvider.notifier).checkVerification(),
      onPlain: () => AppTexts.verifyNotYet,
    );
  }

  Future<void> _resend() async {
    await _run(
      () => ref.read(sessionControllerProvider.notifier).resendVerification(),
      onPlain: () => AppTexts.verifyResendFailed,
      sentMessage: AppTexts.verifyResent,
    );
  }

  /// Menjalankan satu aksi lalu menampilkan hasilnya. [onPlain] dipakai bila
  /// tidak ada galat, tidak terverifikasi, dan tidak ada email terkirim.
  Future<void> _run(
    Future<VerificationOutcome> Function() action, {
    required String Function() onPlain,
    String? sentMessage,
  }) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
      _isError = false;
    });
    final VerificationOutcome outcome = await action();
    if (!mounted) {
      return;
    }
    final ApiException? apiError = outcome.error;
    final String? error = apiError == null
        ? null
        : AuthErrors.message(apiError);
    setState(() {
      _busy = false;
      if (error != null) {
        _message = error;
        _isError = true;
      } else if (outcome.verified) {
        _message = null;
      } else if (outcome.sent && sentMessage != null) {
        _message = null;
      } else {
        _message = onPlain();
      }
    });
    if (error == null && outcome.sent && sentMessage != null && mounted) {
      Snack.show(context, sentMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SessionState session = ref.watch(sessionControllerProvider);
    if (session is! SignedIn) {
      return const Scaffold();
    }
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final String? message = _message;

    return AuthPage(
      title: AppTexts.verifyTitle,
      children: <Widget>[
        SurfaceCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LandIn(
                child: Icon(
                  RbIcons.mail,
                  size: RbSize.icon,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Text(
                  AppTexts.verifyBody(session.profile.email),
                  style: text.body,
                ),
              ),
            ],
          ),
        ),
        if (session.mailNotSent) ...<Widget>[
          SizedBox(height: space.md),
          Text(AppTexts.verifyMailNotSent, style: text.small),
        ],
        if (message != null) ...<Widget>[
          SizedBox(height: space.lg),
          if (_isError)
            ErrorAlert(icon: RbIcons.errorField, message: message)
          else
            Semantics(
              liveRegion: true,
              container: true,
              child: Text(message, style: text.small),
            ),
        ],
        SizedBox(height: space.xl),
        TapShrink(
          child: FilledButton(
            key: const Key('verify_done_button'),
            onPressed: _busy ? null : _check,
            child: Text(_busy ? AppTexts.processing : AppTexts.verifyDone),
          ),
        ),
        SizedBox(height: space.sm),
        TapShrink(
          child: OutlinedButton(
            key: const Key('verify_resend_button'),
            onPressed: _busy ? null : _resend,
            child: const Text(AppTexts.verifyResend),
          ),
        ),
        SizedBox(height: space.sm),
        TextButton(
          key: const Key('verify_sign_out_button'),
          onPressed: _busy ? null : () => confirmAndSignOut(context, ref),
          child: const Text(AppTexts.signOutAction),
        ),
        // Server mengizinkan hapus akun tanpa verifikasi, mis. bila email
        // salah ketik saat daftar.
        TextButton(
          key: const Key('verify_delete_account_button'),
          onPressed: _busy ? null : () => context.push(AppRoutes.deleteAccount),
          child: const Text(AppTexts.deleteAccountAction),
        ),
      ],
    );
  }
}
