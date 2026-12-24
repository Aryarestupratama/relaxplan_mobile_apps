import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/stats/data/recap_image_service.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/stats/ui/donut_painter.dart';
import 'package:relaxplan/features/stats/ui/share_permission_dialog.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Bagikan rekap: pratinjau kartu rekap dan pilihannya (lanjutan SCR-P42,
/// FR-P054). Pratinjau adalah gambar yang dibagikan: kartu yang sama direkam
/// di perangkat setelah pengguna memilih tujuan (RULE-P031). Tiga sakelar
/// (Nama tugas, Data tidur, Namaku) selalu OFF saat layar dibuka dan tidak
/// diingat antar sesi (OQ-P151b). Gaya mengubah isi kartu (OQ-P152b):
/// Ringkas = donat + statistik, Kategori = donat besar + legenda, Fokus =
/// cincin waktu fokus + sesi + hari terbaik.
class ShareRecapScreen extends ConsumerStatefulWidget {
  const ShareRecapScreen({super.key});

  @override
  ConsumerState<ShareRecapScreen> createState() => _ShareRecapScreenState();
}

class _ShareRecapScreenState extends ConsumerState<ShareRecapScreen> {
  int _style = 0;

  /// Nama tugas, Data tidur, Namaku; OFF setiap layar dibuka.
  final List<bool> _show = <bool>[false, false, false];
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

  /// Merekam kartu (termasuk latar halaman) menjadi PNG sekitar 1050 px.
  Future<Uint8List?> _capture() async {
    final RenderObject? box = _cardKey.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary) {
      return null;
    }
    final ui.Image image = await box.toImage(pixelRatio: 4);
    try {
      final ByteData? data = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return data?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _run(RecapShareAction action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final RecapImageService service = ref.read(recapImageServiceProvider);
    final bool gallery = action == RecapShareAction.gallery;
    bool ok = false;
    RecapSaveResult? saved;
    try {
      final Uint8List? png = await _capture();
      if (png != null) {
        if (gallery) {
          saved = await service.saveToGallery(png);
          ok = saved == RecapSaveResult.saved;
        } else {
          ok = await service.share(png, fileName: AppTexts.shareFileName);
        }
      }
    } on Object {
      ok = false;
      saved = null;
    }
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    if (ok) {
      if (gallery) {
        Snack.show(context, AppTexts.shareSaved);
      }
    } else if (saved == RecapSaveResult.denied) {
      await _askPermission(service);
    } else {
      Snack.show(
        context,
        gallery ? AppTexts.shareSaveFailed : AppTexts.shareFailed,
      );
    }
  }

  /// Izin simpan ditolak: pesan tenang dengan "Buka pengaturan" dan
  /// "Bagikan saja" (OQ-P152c).
  Future<void> _askPermission(RecapImageService service) async {
    final SharePermissionChoice? choice = await showSharePermissionDialog(
      context,
    );
    if (!mounted) {
      return;
    }
    switch (choice) {
      case SharePermissionChoice.openSettings:
        await service.openAppSettings();
      case SharePermissionChoice.shareInstead:
        await _run(RecapShareAction.system);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(
        backgroundColor: colors.pageBg,
        centerTitle: false,
        leading: IconButton(
          key: const Key('share_close'),
          tooltip: AppTexts.recapClose,
          icon: const Icon(RbIcons.close),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.statsRecap),
        ),
        title: Text(AppTexts.recapShare, style: text.h3),
      ),
      body: ListView(
        padding: EdgeInsets.all(space.screenPadding),
        children: <Widget>[
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 264),
              child: _preview(),
            ),
          ),
          SizedBox(height: space.sectionGap),
          Text(AppTexts.shareStyleTitle, style: text.h3),
          SizedBox(height: space.sm),
          Wrap(
            spacing: space.sm,
            runSpacing: space.sm,
            children: <Widget>[
              for (int i = 0; i < AppTexts.shareStyles.length; i++)
                AppChip(
                  key: Key('share_style_$i'),
                  label: AppTexts.shareStyles[i],
                  selected: _style == i,
                  onTap: () => setState(() => _style = i),
                ),
            ],
          ),
          SizedBox(height: space.sectionGap),
          Text(AppTexts.shareShowTitle, style: text.h3),
          SizedBox(height: space.sm),
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (
                  int i = 0;
                  i < AppTexts.shareOptions.length;
                  i++
                ) ...<Widget>[
                  if (i > 0) Divider(height: 1, color: colors.hairline),
                  SwitchListTile(
                    key: Key('share_option_$i'),
                    title: Text(AppTexts.shareOptions[i], style: text.body),
                    subtitle: Text(
                      AppTexts.shareOptionNote,
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                    value: _show[i],
                    onChanged: (bool value) => setState(() => _show[i] = value),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: space.md),
          Container(
            key: const Key('share_privacy_note'),
            padding: EdgeInsets.all(space.cardPadding),
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: RbRadius.card,
            ),
            child: Text(
              AppTexts.sharePrivacyNote,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: colors.card,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.md,
              space.screenPadding,
              space.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilledButton.icon(
                  key: const Key('share_send'),
                  onPressed: _busy
                      ? null
                      : () => unawaited(_run(RecapShareAction.system)),
                  icon: const Icon(RbIcons.share),
                  label: const Text(AppTexts.shareAction),
                ),
                SizedBox(height: space.xs),
                TextButton(
                  key: const Key('share_save'),
                  onPressed: _busy
                      ? null
                      : () => unawaited(_run(RecapShareAction.gallery)),
                  child: const Text(AppTexts.shareSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _preview() {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime monday = WeekStats.mondayOf(ref.watch(clockProvider)());
    final List<FocusSession> focus =
        ref.watch(statsFocusProvider).value ?? const <FocusSession>[];
    final WeekStats stats = WeekStats.from(
      monday: monday,
      tasks: ref.watch(tasksProvider).value ?? const <Task>[],
      focus: focus,
    );
    // Hanya sesi fokus yang selesai penuh; jeda tidak dihitung.
    final int sessions = focus
        .where(
          (FocusSession s) =>
              s.kind == 'focus' &&
              s.completed &&
              !s.isDeleted &&
              WeekStats.dayIndex(monday, s.startedAt) != null,
        )
        .length;
    final List<int> best = stats.bestDays;
    // Data pribadi hanya dihitung bila sakelarnya dinyalakan.
    final List<String> taskTitles = !_show[0]
        ? const <String>[]
        : _doneTitles(monday);
    final int? sleepAverage = !_show[1]
        ? null
        : SleepStats.summarizeWeek(
            ref.watch(sleepLogsProvider).value ?? const <SleepLog>[],
            monday,
          ).averageMinutes;
    final SessionState session = ref.watch(sessionControllerProvider);
    final String name = _show[2] && session is SignedIn
        ? session.profile.name.trim()
        : '';
    final String bestDay = switch (best.length) {
      0 => '–',
      1 => AppTexts.statsDayNames[best.first],
      _ => <String>[for (final int i in best) AppTexts.statsDays[i]].join(', '),
    };

    final Widget card = SurfaceCard(
      key: const Key('share_preview'),
      child: Column(
        children: <Widget>[
          Wrap(
            spacing: space.sm,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Text(AppTexts.shareCardTitle, style: text.caption),
              Text(
                AppTexts.statsRange(
                  monday,
                  DateTime(monday.year, monday.month, monday.day + 6),
                ),
                style: text.caption.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
          if (name.isNotEmpty) ...<Widget>[
            SizedBox(height: space.xs),
            Text(
              name,
              key: const Key('share_card_name'),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.caption.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
          ...switch (_style) {
            1 => _categoryBody(stats),
            2 => _focusBody(stats, sessions, bestDay),
            _ => _summaryBody(stats, sessions, bestDay),
          },
          if (sleepAverage != null) ...<Widget>[
            SizedBox(height: space.xs),
            Row(
              key: const Key('share_card_sleep'),
              children: <Widget>[
                _stat(
                  AppTexts.statsDuration(sleepAverage * 60),
                  AppTexts.shareSleepUnit,
                ),
              ],
            ),
          ],
          if (taskTitles.isNotEmpty) ...<Widget>[
            SizedBox(height: space.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                key: const Key('share_card_tasks'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppTexts.shareTasksLabel,
                    style: text.caption.copyWith(fontWeight: FontWeight.w700),
                  ),
                  for (final String title in taskTitles)
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                ],
              ),
            ),
          ],
          SizedBox(height: space.md),
          Text(
            AppTexts.shareAppName,
            style: text.caption.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            AppTexts.shareTagline,
            textAlign: TextAlign.center,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
    // Gambar yang dibagikan tidak ikut skala teks sistem; pratinjau sama
    // dengan gambar itu.
    return RepaintBoundary(
      key: _cardKey,
      child: ColoredBox(
        color: colors.pageBg,
        child: Padding(
          padding: EdgeInsets.all(space.md),
          child: MediaQuery.withNoTextScaling(child: card),
        ),
      ),
    );
  }

  Widget _headline(bool active) => Text(
    active ? AppTexts.shareHeadline : AppTexts.recapTitleQuiet,
    textAlign: TextAlign.center,
    style: context.rbText.h3,
  );

  /// Angka dan label di tengah cincin; mengecil bila skala teks besar agar
  /// tetap di dalam cincin.
  Widget _ringCenter(String value, String label, TextStyle valueStyle) {
    return SizedBox(
      width: 92,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: <Widget>[
            Text(value, style: valueStyle),
            Text(label, style: context.rbText.caption),
          ],
        ),
      ),
    );
  }

  /// Ringkas: donat per kategori, kalimat, dan tiga statistik.
  List<Widget> _summaryBody(WeekStats stats, int sessions, String bestDay) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return <Widget>[
      SizedBox(height: space.md),
      SizedBox(
        width: 128,
        height: 128,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            // Hiasan lavender di belakang donat (mockup).
            Positioned(
              right: -36,
              top: 4,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: colors.soft,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            CustomPaint(
              size: const Size.square(128),
              painter: DonutPainter(
                values: <int>[
                  for (final entry in stats.byCategory) entry.value,
                ],
                fills: <Color>[colors.primary, colors.soft, colors.border],
                track: colors.surfaceAlt,
                stroke: 12,
              ),
            ),
            _ringCenter('${stats.done}', AppTexts.recapDoneLabel, text.h1),
          ],
        ),
      ),
      SizedBox(height: space.md),
      _headline(stats.done > 0),
      SizedBox(height: space.md),
      IntrinsicHeight(
        key: const Key('share_card_summary'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: space.xs,
          children: <Widget>[
            _stat(
              AppTexts.statsDuration(stats.focusSeconds),
              AppTexts.shareFocusUnit,
            ),
            _stat(AppTexts.shareSessions(sessions), AppTexts.shareSessionUnit),
            _stat(bestDay, AppTexts.shareBestUnit),
          ],
        ),
      ),
    ];
  }

  /// Kategori: donat besar dan legenda (tiga baris; sisanya "Lainnya").
  List<Widget> _categoryBody(WeekStats stats) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> map = ref.watch(categoryMapProvider);
    final List<Color> fills = <Color>[
      colors.primary,
      colors.soft,
      colors.border,
    ];
    final List<MapEntry<String, int>> rows = <MapEntry<String, int>>[];
    for (int i = 0; i < stats.byCategory.length; i++) {
      final MapEntry<String?, int> e = stats.byCategory[i];
      if (stats.byCategory.length > 3 && i >= 2) {
        final int rest = stats.byCategory
            .skip(2)
            .fold(0, (int a, MapEntry<String?, int> x) => a + x.value);
        rows.add(MapEntry<String, int>(AppTexts.shareOthers, rest));
        break;
      }
      rows.add(
        MapEntry<String, int>(
          map[e.key]?.name ?? AppTexts.statsNoCategory,
          e.value,
        ),
      );
    }
    return <Widget>[
      SizedBox(height: space.md),
      SizedBox(
        key: const Key('share_card_donut_big'),
        width: 160,
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            CustomPaint(
              size: const Size.square(160),
              painter: DonutPainter(
                values: <int>[
                  for (final entry in stats.byCategory) entry.value,
                ],
                fills: fills,
                track: colors.surfaceAlt,
                stroke: 18,
              ),
            ),
            _ringCenter('${stats.done}', AppTexts.recapDoneLabel, text.h1),
          ],
        ),
      ),
      SizedBox(height: space.md),
      _headline(stats.done > 0),
      if (rows.isNotEmpty) ...<Widget>[
        SizedBox(height: space.md),
        Column(
          key: const Key('share_card_legend'),
          children: <Widget>[
            for (int i = 0; i < rows.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: space.xs),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: fills[i],
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.border),
                      ),
                    ),
                    SizedBox(width: space.xs),
                    Expanded(
                      child: Text(
                        rows[i].key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.caption,
                      ),
                    ),
                    Text(
                      '${rows[i].value}',
                      style: text.caption.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    ];
  }

  /// Fokus: cincin waktu fokus, sesi, dan hari terbaik. Cincin penuh bila
  /// ada waktu fokus minggu ini (belum ada target; tanpa angka karangan).
  List<Widget> _focusBody(WeekStats stats, int sessions, String bestDay) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool any = stats.focusSeconds > 0;
    return <Widget>[
      SizedBox(height: space.md),
      SizedBox(
        key: const Key('share_card_focus_ring'),
        width: 128,
        height: 128,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            CustomPaint(
              size: const Size.square(128),
              painter: DonutPainter(
                values: <int>[if (any) 1],
                fills: <Color>[colors.primary],
                track: colors.surfaceAlt,
                stroke: 12,
              ),
            ),
            _ringCenter(
              AppTexts.statsDuration(stats.focusSeconds),
              AppTexts.shareFocusUnit,
              text.h3,
            ),
          ],
        ),
      ),
      SizedBox(height: space.md),
      _headline(any),
      SizedBox(height: space.md),
      IntrinsicHeight(
        key: const Key('share_card_focus_stats'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: space.xs,
          children: <Widget>[
            _stat(AppTexts.shareSessions(sessions), AppTexts.shareSessionUnit),
            _stat(bestDay, AppTexts.shareBestUnit),
          ],
        ),
      ),
    ];
  }

  /// Sampai tiga judul tugas selesai minggu ini, yang terbaru dulu.
  List<String> _doneTitles(DateTime monday) {
    final List<Task> done =
        (ref.watch(tasksProvider).value ?? const <Task>[])
            .where(
              (Task t) =>
                  t.status == TaskStatus.done &&
                  !t.isDeleted &&
                  WeekStats.dayIndex(monday, t.completedAt) != null,
            )
            .toList()
          ..sort(
            (Task a, Task b) =>
                (b.completedAt ?? '').compareTo(a.completedAt ?? ''),
          );
    return <String>[for (final Task t in done.take(3)) t.title];
  }

  Widget _stat(String value, String unit) {
    final colors = context.rbColors;
    final text = context.rbText;
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(context.rbSpace.xs),
        decoration: BoxDecoration(
          border: Border.all(color: colors.border),
          borderRadius: RbRadius.input,
        ),
        child: Column(
          children: <Widget>[
            Text(
              value,
              textAlign: TextAlign.center,
              style: text.caption.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              unit,
              textAlign: TextAlign.center,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
