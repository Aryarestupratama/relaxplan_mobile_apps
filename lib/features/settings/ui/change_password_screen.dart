import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/auth/ui/password_rules.dart';
import 'package:relaxplan/shared/widgets/password_field.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ubah kata sandi (mockup, sub-layar Ubah profil). Hanya tampilan: isian
/// diperiksa di perangkat, tetapi belum dikirim ke server (OQ-P107).
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _new = TextEditingController();
  final TextEditingController _repeat = TextEditingController();
  String? _currentError;
  String? _newError;
  String? _repeatError;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _save() {
    final String? currentError = _current.text.isEmpty
        ? AppTexts.changePasswordCurrentEmpty
        : null;
    final String? newError =
        _new.text.length < AppConstants.fallbackPasswordMinChars
        ? AppTexts.passwordRuleLength(AppConstants.fallbackPasswordMinChars)
        : null;
    final String? repeatError = _repeat.text != _new.text
        ? AppTexts.changePasswordMismatch
        : null;
    setState(() {
      _currentError = currentError;
      _newError = newError;
      _repeatError = repeatError;
    });
    if (currentError == null && newError == null && repeatError == null) {
      Snack.show(context, AppTexts.settingsSoon);
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(AppTexts.changePasswordTitle, style: text.h1),
                  ),
                  SizedBox(height: space.sm),
                  Text(AppTexts.changePasswordIntro, style: text.small),
                  SizedBox(height: space.lg),
                  PasswordField(
                    key: const Key('password_current'),
                    controller: _current,
                    label: AppTexts.changePasswordCurrent,
                    errorText: _currentError,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.password],
                    onChanged: (_) => setState(() => _currentError = null),
                  ),
                  SizedBox(height: space.md),
                  PasswordField(
                    key: const Key('password_new'),
                    controller: _new,
                    label: AppTexts.changePasswordNew,
                    errorText: _newError,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    onChanged: (_) => setState(() => _newError = null),
                  ),
                  SizedBox(height: space.md),
                  PasswordRules(password: _new.text),
                  SizedBox(height: space.md),
                  PasswordField(
                    key: const Key('password_repeat'),
                    controller: _repeat,
                    label: AppTexts.changePasswordRepeat,
                    errorText: _repeatError,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    onChanged: (_) => setState(() => _repeatError = null),
                    onSubmitted: (_) => _save(),
                  ),
                  SizedBox(height: space.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      key: const Key('password_forgot'),
                      onPressed: () =>
                          Snack.show(context, AppTexts.settingsSoon),
                      child: const Text(AppTexts.forgotPasswordLink),
                    ),
                  ),
                  SizedBox(height: space.md),
                  SurfaceCard(
                    color: colors.softLavender,
                    child: Text(AppTexts.changePasswordNote, style: text.small),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('password_save'),
                  onPressed: _save,
                  child: const Text(AppTexts.changePasswordSave),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
