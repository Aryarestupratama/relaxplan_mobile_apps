import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_controller.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_state.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/reminders/ui/battery_guide_card.dart';
import 'package:relaxplan/features/reminders/ui/permission_status_card.dart';
import 'package:relaxplan/features/reminders/ui/sleep_setup_card.dart';

/// Penyiapan pengingat (SCR-P07, FR-P011): menjelaskan izin notifikasi dan
/// alarm tepat waktu sebelum memintanya, lalu panduan penghemat baterai.
///
/// [firstRun] `true`: dibuka satu kali setelah masuk (diarahkan router),
/// berakhir dengan "Mulai pakai" atau "Nanti saja". `false`: dibuka lagi
/// dari Pengaturan dan ditutup dengan "Selesai" atau tombol kembali.
///
/// Jam tidur dan target tidur ikut layar ini sejak Fase 2 (FR-P025,
/// TASK-P077): kartu [SleepSetupCard] di antara izin dan panduan baterai.
class ReminderSetupScreen extends ConsumerStatefulWidget {
  const ReminderSetupScreen({required this.firstRun, super.key});

  final bool firstRun;

  @override
  ConsumerState<ReminderSetupScreen> createState() =>
      _ReminderSetupScreenState();
}

class _ReminderSetupScreenState extends ConsumerState<ReminderSetupScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pengguna mungkin baru mengubah izin di pengaturan sistem.
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(reminderSetupControllerProvider.notifier).refresh());
    }
  }

  Future<void> _finish() async {
    if (widget.firstRun) {
      await ref.read(setupPendingProvider.notifier).complete();
    }
    if (!mounted) {
      return;
    }
    if (widget.firstRun) {
      context.go(AppRoutes.home);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  PermissionCardStatus _statusOf(bool? enabled) {
    if (enabled == null) {
      return PermissionCardStatus.checking;
    }
    return enabled
        ? PermissionCardStatus.active
        : PermissionCardStatus.inactive;
  }

  @override
  Widget build(BuildContext context) {
    final ReminderSetupState state = ref.watch(reminderSetupControllerProvider);
    final ReminderSetupController controller = ref.read(
      reminderSetupControllerProvider.notifier,
    );
    final ReminderPermissionStatus? status = state.status;
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;

    final PermissionCardStatus notifStatus = _statusOf(
      status?.notificationsEnabled,
    );
    final PermissionCardStatus exactStatus = _statusOf(
      status?.exactAlarmsAllowed,
    );

    // Penjelasan selalu tampil sebelum tombol yang meminta izin. Setelah
    // dialog pernah ditampilkan, penolakan diarahkan ke pengaturan sistem.
    final String notifMessage = switch (notifStatus) {
      PermissionCardStatus.active => AppTexts.notifCardOn,
      PermissionCardStatus.inactive when state.notificationAsked =>
        AppTexts.notifCardDenied,
      _ => AppTexts.notifCardWhy,
    };
    final String? notifAction = notifStatus == PermissionCardStatus.inactive
        ? (state.notificationAsked
              ? AppTexts.notifCardOpenSettings
              : AppTexts.notifCardAllow)
        : null;
    final VoidCallback? notifTap = notifAction == null || state.busy
        ? null
        : () => unawaited(
            state.notificationAsked
                ? controller.openNotificationSettings()
                : controller.requestNotifications(),
          );

    final bool exactInactive = exactStatus == PermissionCardStatus.inactive;

    return Scaffold(
      appBar: widget.firstRun
          ? null
          : AppBar(title: const Text(AppTexts.remindersTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            if (widget.firstRun) ...<Widget>[
              Icon(
                RbIcons.bell,
                size: RbSize.categoryIconCircle,
                color: colors.primary,
              ),
              SizedBox(height: space.md),
              Semantics(
                header: true,
                child: Text(AppTexts.setupTitle, style: text.h1),
              ),
              SizedBox(height: space.sm),
              Text(AppTexts.setupSubtitle, style: text.body),
              SizedBox(height: space.sectionGap),
            ],
            PermissionStatusCard(
              icon: RbIcons.bell,
              title: AppTexts.notifCardTitle,
              status: notifStatus,
              message: notifMessage,
              actionLabel: notifAction,
              onAction: notifTap,
              actionKey: const Key('notif_card_action'),
            ),
            SizedBox(height: space.cardGap),
            PermissionStatusCard(
              icon: RbIcons.alarm,
              title: AppTexts.exactCardTitle,
              status: exactStatus,
              message: exactStatus == PermissionCardStatus.active
                  ? AppTexts.exactCardOn
                  : AppTexts.exactCardWhy,
              actionLabel: exactInactive ? AppTexts.exactCardOpen : null,
              onAction: exactInactive && !state.busy
                  ? () => unawaited(controller.requestExactAlarms())
                  : null,
              actionKey: const Key('exact_card_action'),
              prominent: false,
            ),
            const SleepSetupCard(),
            SizedBox(height: space.cardGap),
            BatteryGuideCard(
              onOpenBattery: () => unawaited(controller.openBatterySettings()),
              onOpenAppInfo: () => unawaited(controller.openAppDetails()),
            ),
            if (state.openFailed) ...<Widget>[
              SizedBox(height: space.md),
              Semantics(
                liveRegion: true,
                child: Text(AppTexts.settingsOpenFailed, style: text.small),
              ),
            ],
            SizedBox(height: space.sectionGap),
            if (widget.firstRun) ...<Widget>[
              FilledButton(
                key: const Key('setup_start'),
                onPressed: () => unawaited(_finish()),
                child: const Text(AppTexts.setupStart),
              ),
              SizedBox(height: space.sm),
              TextButton(
                key: const Key('setup_later'),
                onPressed: () => unawaited(_finish()),
                child: const Text(AppTexts.setupLater),
              ),
              SizedBox(height: space.md),
              Text(
                AppTexts.setupFooter,
                style: text.small.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ] else
              FilledButton(
                key: const Key('setup_finish'),
                onPressed: () => unawaited(_finish()),
                child: const Text(AppTexts.setupFinish),
              ),
          ],
        ),
      ),
    );
  }
}
