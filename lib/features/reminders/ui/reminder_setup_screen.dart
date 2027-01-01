import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_controller.dart';
import 'package:relaxplan/features/reminders/state/reminder_setup_state.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/reminders/ui/battery_guide_card.dart';
import 'package:relaxplan/features/reminders/ui/permission_status_card.dart';
import 'package:relaxplan/features/reminders/ui/setup_bedtime_pill.dart';
import 'package:relaxplan/features/reminders/ui/setup_row.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/bedtime_picker.dart';
import 'package:relaxplan/features/settings/ui/sleep_saver.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Penyiapan pengingat (SCR-P07, FR-P011, mockup 7). Kunjungan pertama
/// hanya berisi dua kartu (saklar izin notifikasi; jam tidur) dan catatan
/// singkat. Izin alarm tepat waktu dan panduan penghemat baterai tampil
/// saat layar dibuka dari Pengaturan. Penjelasan selalu terlihat sebelum
/// izin diminta, dan penolakan bukan galat (RULE-P074).
///
/// [firstRun] `true`: dibuka satu kali setelah masuk (diarahkan router),
/// berakhir dengan "Mulai pakai" atau "Nanti saja" yang menempel di
/// bawah layar. `false`: dibuka lagi dari Pengaturan dan ditutup dengan
/// "Selesai" atau tombol kembali.
///
/// Jam tidur ikut layar ini sejak Fase 2 (FR-P025, TASK-P077); targetnya
/// ditampilkan di keterangan dan diubah di Pengaturan tidur (SCR-P31).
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

  Future<void> _pickBedtime(String current) async {
    final String? chosen = await BedtimePicker.pick(context, current);
    if (chosen == null || !mounted) {
      return;
    }
    await SleepSaver.saveBedtime(context, ref, chosen);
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
    // Bila pengaturan belum terbaca atau gagal dibaca, baris jam tidur tidak
    // tampil: izin notifikasi tidak boleh terhalang olehnya.
    final SettingsRow? sleep = ref.watch(settingsProvider).value;
    final ReminderPermissionStatus? status = state.status;
    final text = context.rbText;
    final colors = context.rbColors;
    final space = context.rbSpace;

    final bool? notifEnabled = status?.notificationsEnabled;
    final bool notifDenied = notifEnabled == false && state.notificationAsked;
    // Saklar tidak bisa mencabut izin dari dalam aplikasi: saat sudah
    // menyala atau pernah ditolak, mengetuknya membuka pengaturan sistem.
    final VoidCallback? notifToggle = notifEnabled == null || state.busy
        ? null
        : () => unawaited(
            notifEnabled || state.notificationAsked
                ? controller.openNotificationSettings()
                : controller.requestNotifications(),
          );

    final PermissionCardStatus exactStatus = _statusOf(
      status?.exactAlarmsAllowed,
    );
    final bool exactInactive = exactStatus == PermissionCardStatus.inactive;
    final double edge = widget.firstRun
        ? space.guestPadding
        : space.screenPadding;

    return Scaffold(
      appBar: widget.firstRun
          ? null
          : AppBar(title: const Text(AppTexts.remindersTitle)),
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: EdgeInsets.fromLTRB(edge, edge, edge, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (widget.firstRun) ...<Widget>[
                    _SamplePanel(
                      time: AppTexts.clockText(sleep?.bedtime ?? '21:00'),
                    ),
                    SizedBox(height: space.lg),
                    Semantics(
                      header: true,
                      child: Text(AppTexts.setupTitle, style: text.h1),
                    ),
                    SizedBox(height: space.sm),
                    Text(AppTexts.setupSubtitle, style: text.body),
                    SizedBox(height: space.sectionGap),
                  ],
                  SurfaceCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Digabung agar TalkBack membaca judul, penjelasan,
                        // dan keadaan saklar sebagai satu kontrol.
                        MergeSemantics(
                          child: SetupRow(
                            icon: RbIcons.bell,
                            iconBackground: colors.soft,
                            title: AppTexts.notifRowTitle,
                            hint: AppTexts.notifRowHint,
                            trailing: Switch(
                              key: const Key('notif_switch'),
                              value: notifEnabled ?? false,
                              onChanged: notifToggle == null
                                  ? null
                                  : (bool _) => notifToggle(),
                            ),
                          ),
                        ),
                        if (notifDenied)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              space.cardPadding,
                              0,
                              space.cardPadding,
                              space.cardPadding,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  AppTexts.notifCardDenied,
                                  style: text.small,
                                ),
                                TextButton(
                                  key: const Key('notif_open_settings'),
                                  onPressed: state.busy
                                      ? null
                                      : () => unawaited(
                                          controller.openNotificationSettings(),
                                        ),
                                  child: const Text(
                                    AppTexts.notifCardOpenSettings,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (sleep != null) ...<Widget>[
                          Divider(height: 1, color: colors.border),
                          SetupRow(
                            icon: RbIcons.sleep,
                            iconBackground: colors.soft,
                            title: AppTexts.sleepBedtimeLabel,
                            hint: AppTexts.setupSleepTarget(
                              sleep.sleepTargetMinutes,
                            ),
                            trailing: SetupBedtimePill(
                              key: const Key('setup_bedtime_pill'),
                              bedtime: sleep.bedtime,
                              onTap: () =>
                                  unawaited(_pickBedtime(sleep.bedtime)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (widget.firstRun) ...<Widget>[
                    SizedBox(height: space.md),
                    Text(
                      AppTexts.setupFooter,
                      style: text.small.copyWith(color: colors.textSecondary),
                    ),
                  ] else ...<Widget>[
                    if (sleep != null) ...<Widget>[
                      SizedBox(height: space.sm),
                      Text(
                        AppTexts.setupSleepHint,
                        style: text.small.copyWith(color: colors.textSecondary),
                      ),
                    ],
                    SizedBox(height: space.cardGap),
                    PermissionStatusCard(
                      icon: RbIcons.alarm,
                      title: AppTexts.exactCardTitle,
                      status: exactStatus,
                      message: exactStatus == PermissionCardStatus.active
                          ? AppTexts.exactCardOn
                          : AppTexts.exactCardWhy,
                      actionLabel: exactInactive
                          ? AppTexts.exactCardOpen
                          : null,
                      onAction: exactInactive && !state.busy
                          ? () => unawaited(controller.requestExactAlarms())
                          : null,
                      actionKey: const Key('exact_card_action'),
                      prominent: false,
                    ),
                    SizedBox(height: space.cardGap),
                    BatteryGuideCard(
                      onOpenBattery: () =>
                          unawaited(controller.openBatterySettings()),
                      onOpenAppInfo: () =>
                          unawaited(controller.openAppDetails()),
                    ),
                  ],
                  if (state.openFailed) ...<Widget>[
                    SizedBox(height: space.md),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        AppTexts.settingsOpenFailed,
                        style: text.small,
                      ),
                    ),
                  ],
                  SizedBox(height: space.sectionGap),
                ]),
              ),
            ),
            // Tombol menempel di bawah layar bila isi pendek, dan ikut
            // tergulir bila isi panjang atau teks diperbesar (RULE-P055).
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(edge, 0, edge, edge),
                  child: widget.firstRun
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            TapShrink(
                              child: FilledButton(
                                key: const Key('setup_start'),
                                onPressed: () => unawaited(_finish()),
                                child: const Text(AppTexts.setupStart),
                              ),
                            ),
                            SizedBox(height: space.sm),
                            TextButton(
                              key: const Key('setup_later'),
                              onPressed: () => unawaited(_finish()),
                              child: const Text(AppTexts.setupLater),
                            ),
                          ],
                        )
                      : TapShrink(
                          child: FilledButton(
                            key: const Key('setup_finish'),
                            onPressed: () => unawaited(_finish()),
                            child: const Text(AppTexts.setupFinish),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contoh notifikasi istirahat (dekoratif, bukan notifikasi sungguhan).
class _SamplePanel extends StatelessWidget {
  const _SamplePanel({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 168),
          alignment: Alignment.center,
          padding: EdgeInsets.all(space.lg),
          decoration: BoxDecoration(
            color: colors.surfaceAlt,
            borderRadius: RbRadius.panel,
          ),
          child: Container(
            padding: EdgeInsets.all(space.md),
            decoration: BoxDecoration(
              color: colors.card,
              borderRadius: RbRadius.card,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      RbIcons.bell,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                    SizedBox(width: space.sm),
                    Expanded(child: Text(AppTexts.appName, style: text.small)),
                    Text(time, style: text.caption),
                  ],
                ),
                SizedBox(height: space.xs),
                Text(AppTexts.sleepReminderBody, style: text.small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
