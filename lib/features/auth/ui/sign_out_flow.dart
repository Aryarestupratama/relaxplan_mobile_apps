import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Alur keluar sukarela (Architecture 6.5): mencoba sinkron dulu, lalu
/// konfirmasi (dengan peringatan bila masih ada perubahan yang belum
/// tersimpan di server), lalu keluar dan hapus data lokal. Router membawa
/// pengguna ke Masuk.
Future<void> confirmAndSignOut(BuildContext context, WidgetRef ref) async {
  final SessionController controller = ref.read(
    sessionControllerProvider.notifier,
  );
  await ref.read(syncControllerProvider.notifier).syncBeforeSignOut();
  if (!context.mounted) {
    return;
  }
  final bool unsynced = await controller.hasUnsyncedChanges();
  if (!context.mounted) {
    return;
  }
  final bool confirmed = await AppConfirmDialog.show(
    context,
    title: AppTexts.signOutTitle,
    message: unsynced ? AppTexts.signOutUnsyncedBody : AppTexts.signOutBody,
    confirmLabel: AppTexts.signOutAction,
    destructive: true,
  );
  if (!confirmed || !context.mounted) {
    return;
  }
  final bool done = await controller.signOut();
  if (!done && context.mounted) {
    Snack.show(context, AppTexts.signOutFailed);
  }
}
