import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/settings/ui/profile_card.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Ubah profil (sub-layar SCR-P18, mockup 39): avatar, nama panggilan, nama lengkap,
/// email (hanya baca), kampus, jurusan, dan baris Ubah kata sandi. Baru
/// halamannya (TASK-P108): server belum punya rute ubah profil atau ubah
/// kata sandi (OQ-P25), jadi "Simpan perubahan", "Ganti foto", dan
/// "Ubah kata sandi" hanya memberi kabar "segera hadir". Pemetaan nama
/// panggilan dan nama lengkap ke satu kolom `name` masih terbuka (OQ-P97),
/// sehingga hanya nama lengkap yang diisi dari akun.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _nickname = TextEditingController();
  late final TextEditingController _fullName;
  final TextEditingController _campus = TextEditingController();
  final TextEditingController _major = TextEditingController();
  late final String _email;

  @override
  void initState() {
    super.initState();
    final SessionState session = ref.read(sessionControllerProvider);
    final String name = session is SignedIn ? session.profile.name : '';
    _email = session is SignedIn ? session.profile.email : '';
    _fullName = TextEditingController(text: name);
  }

  @override
  void dispose() {
    _nickname.dispose();
    _fullName.dispose();
    _campus.dispose();
    _major.dispose();
    super.dispose();
  }

  void _soon() => Snack.show(context, AppTexts.settingsSoon);

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final Widget divider = Divider(
      height: RbSize.borderWidth,
      thickness: RbSize.borderWidth,
      color: colors.hairline,
    );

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
                    child: Text(AppTexts.settingsEditProfile, style: text.h1),
                  ),
                  SizedBox(height: space.lg),
                  _AvatarBlock(
                    initials: ProfileCard.initialsOf(_fullName.text),
                    onTap: _soon,
                  ),
                  SizedBox(height: space.lg),
                  InputField(
                    label: AppTexts.nameLabel,
                    hint: AppTexts.nameHint,
                    controller: _nickname,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.nickname],
                  ),
                  SizedBox(height: space.md),
                  InputField(
                    label: AppTexts.profileFullName,
                    hint: AppTexts.profileFullNameHint,
                    controller: _fullName,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.name],
                  ),
                  SizedBox(height: space.md),
                  _ReadOnlyEmail(email: _email),
                  SizedBox(height: space.xs),
                  Text(
                    AppTexts.profileEmailNote,
                    style: text.small.copyWith(color: colors.textSecondary),
                  ),
                  SizedBox(height: space.md),
                  InputField(
                    label: AppTexts.profileCampus,
                    hint: AppTexts.profileCampusHint,
                    controller: _campus,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(height: space.md),
                  InputField(
                    label: AppTexts.profileMajor,
                    hint: AppTexts.profileMajorHint,
                    controller: _major,
                    textInputAction: TextInputAction.done,
                  ),
                  SizedBox(height: space.lg),
                  divider,
                  SettingsTile(
                    plain: true,
                    icon: RbIcons.keyRound,
                    title: AppTexts.profileChangePassword,
                    onTap: () => context.push(AppRoutes.changePassword),
                  ),
                  divider,
                ],
              ),
            ),
            divider,
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('profile_save'),
                  onPressed: _soon,
                  child: const Text(AppTexts.profileSave),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lingkaran avatar berhuruf awal dan "Ganti foto" di sampingnya.
/// Mengganti foto belum ada (kamera dilarang RULE-P041; OQ-P85).
class _AvatarBlock extends StatelessWidget {
  const _AvatarBlock({required this.initials, required this.onTap});

  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Row(
      children: <Widget>[
        Semantics(
          button: true,
          label: AppTexts.profileChangePhoto,
          child: InkResponse(
            key: const Key('profile_avatar'),
            onTap: onTap,
            child: Container(
              width: RbSize.profileAvatar,
              height: RbSize.profileAvatar,
              decoration: BoxDecoration(
                color: colors.soft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: initials.isEmpty
                    ? Icon(
                        RbIcons.account,
                        size: RbSize.icon,
                        color: colors.primary,
                      )
                    : Text(
                        initials,
                        style: text.h2.copyWith(color: colors.primary),
                      ),
              ),
            ),
          ),
        ),
        SizedBox(width: space.sm),
        Flexible(
          child: TextButton.icon(
            key: const Key('profile_change_photo'),
            onPressed: onTap,
            style: TextButton.styleFrom(
              minimumSize: const Size(RbSize.touchTarget, RbSize.touchTarget),
            ),
            icon: Icon(
              RbIcons.camera,
              size: RbSize.iconSmall,
              color: colors.primary,
            ),
            label: Text(
              AppTexts.profileChangePhoto,
              style: text.small.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Email akun: hanya baca, berlatar lembut dengan ikon gembok (mockup 39).
class _ReadOnlyEmail extends StatelessWidget {
  const _ReadOnlyEmail({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ExcludeSemantics(
          child: Text(
            AppTexts.profileEmail,
            style: text.small.copyWith(color: colors.primary),
          ),
        ),
        SizedBox(height: space.xs),
        Semantics(
          label: '${AppTexts.profileEmail}: $email',
          child: ExcludeSemantics(
            child: Container(
              key: const Key('profile_email'),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.md,
              ),
              decoration: BoxDecoration(
                color: colors.tint,
                borderRadius: RbRadius.input,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    RbIcons.lock,
                    size: RbSize.iconSmall,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: space.sm),
                  Expanded(child: Text(email, style: text.body)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
