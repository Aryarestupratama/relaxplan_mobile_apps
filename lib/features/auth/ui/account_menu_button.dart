import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/auth/ui/sign_out_flow.dart';

enum _AccountAction { reminders, terms, privacy, signOut, deleteAccount }

/// Menu akun sementara di Beranda: Pengingat (SCR-P07), Ketentuan, Privasi,
/// Keluar, dan Hapus akun. Diganti layar Pengaturan (TASK-P053, FR-P051).
class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({super.key});

  void _onSelected(BuildContext context, WidgetRef ref, _AccountAction action) {
    switch (action) {
      case _AccountAction.reminders:
        unawaited(context.push(AppRoutes.reminders));
      case _AccountAction.terms:
        unawaited(context.push(AppRoutes.terms));
      case _AccountAction.privacy:
        unawaited(context.push(AppRoutes.privacy));
      case _AccountAction.signOut:
        unawaited(confirmAndSignOut(context, ref));
      case _AccountAction.deleteAccount:
        unawaited(context.push(AppRoutes.deleteAccount));
    }
  }

  PopupMenuItem<_AccountAction> _item(
    BuildContext context, {
    required _AccountAction value,
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final text = context.rbText;
    final space = context.rbSpace;
    return PopupMenuItem<_AccountAction>(
      value: value,
      child: Row(
        children: <Widget>[
          Icon(icon, size: RbSize.iconSmall, color: color),
          SizedBox(width: space.md),
          Expanded(
            child: Text(label, style: text.body.copyWith(color: color)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;

    return PopupMenuButton<_AccountAction>(
      key: const Key('account_menu_button'),
      tooltip: AppTexts.accountMenu,
      icon: const Icon(RbIcons.account),
      onSelected: (_AccountAction action) => _onSelected(context, ref, action),
      itemBuilder: (BuildContext menuContext) =>
          <PopupMenuEntry<_AccountAction>>[
            _item(
              menuContext,
              value: _AccountAction.reminders,
              icon: RbIcons.bell,
              label: AppTexts.remindersTitle,
            ),
            _item(
              menuContext,
              value: _AccountAction.terms,
              icon: RbIcons.terms,
              label: AppTexts.termsLink,
            ),
            _item(
              menuContext,
              value: _AccountAction.privacy,
              icon: RbIcons.privacy,
              label: AppTexts.privacyLink,
            ),
            _item(
              menuContext,
              value: _AccountAction.signOut,
              icon: RbIcons.signOut,
              label: AppTexts.signOutAction,
            ),
            _item(
              menuContext,
              value: _AccountAction.deleteAccount,
              icon: RbIcons.delete,
              label: AppTexts.deleteAccountAction,
              color: colors.danger,
            ),
          ],
    );
  }
}
