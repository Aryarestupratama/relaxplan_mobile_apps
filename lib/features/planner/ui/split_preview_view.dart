import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_conflicts.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/planner/ui/day_plan_card.dart';
import 'package:relaxplan/features/planner/ui/split_rest_day_card.dart';
import 'package:relaxplan/features/planner/ui/split_shortfall_card.dart';
import 'package:relaxplan/features/planner/ui/split_summary_panel.dart';
import 'package:relaxplan/features/planner/ui/split_timeline_row.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';

/// Pratinjau usulan pembagian yang dapat diedit (SCR-P15, FR-P014, mockup
/// 11 dan 15): banner ringkasan, garis waktu hari (baris hari dengan jam,
/// pengingat, tenggat, dan penanda bentrok; hari istirahat), catatan
/// metode, lalu bilah bawah dengan "Terapkan" dan "Susun ulang".
///
/// Tugas baru dibuat hanya saat pengguna menekan Terapkan, dan hanya bila
/// total porsi 100% (FR-P015, RULE-P081). Satu kartu terbuka pada satu
/// waktu; porsi, pindah hari, dan hapus hari ada di kartu yang terbuka.
class SplitPreviewView extends StatefulWidget {
  const SplitPreviewView({
    required this.result,
    required this.preview,
    required this.now,
    required this.onStep,
    required this.onMove,
    required this.onRemove,
    required this.onEvenOut,
    required this.onEdit,
    required this.onApply,
    required this.onStart,
    required this.onEnd,
    this.reminderOffsets = const <int>{},
    this.deadline,
    this.conflicts = const <String, SplitConflict>{},
    this.applying = false,
    this.applyError,
    super.key,
  });

  /// Jawaban server (untuk label "Saran AI" dan hari yang dilewati).
  final SplitResult result;
  final SplitPreview preview;

  /// Jam sekarang, untuk menentukan perlu tidaknya tahun pada tanggal.
  final DateTime now;
  final void Function(int index, int delta) onStep;

  /// Ubah jam mulai atau selesai hari ke-`index` (`HH:mm`).
  final void Function(int index, String time) onStart;
  final void Function(int index, String time) onEnd;

  /// "Ingatkan saya" dari formulir (menit sebelum), ditampilkan di bagian
  /// berjam.
  final Set<int> reminderOffsets;

  /// Tenggat dari formulir (`YYYY-MM-DD`); hari bertanggal sama diberi
  /// chip "Deadline".
  final String? deadline;

  /// Tugas yang bentrok, menurut tanggal bagian (TASK-P074b).
  final Map<String, SplitConflict> conflicts;
  final ValueChanged<int> onMove;
  final ValueChanged<int> onRemove;
  final VoidCallback onEvenOut;

  /// "Susun ulang": kembali ke formulir dengan isian utuh.
  final VoidCallback onEdit;

  /// "Terapkan": hanya aktif bila total 100% dan tidak sedang menerapkan.
  final VoidCallback onApply;
  final bool applying;

  /// Pesan bila Terapkan gagal; pilihan pengguna tetap utuh.
  final String? applyError;

  @override
  State<SplitPreviewView> createState() => _SplitPreviewViewState();
}

class _SplitPreviewViewState extends State<SplitPreviewView> {
  /// Tanggal kartu yang terbuka; null bila semua tertutup. Dikunci pada
  /// tanggal (bukan urutan) supaya tetap benar saat hari dihapus.
  String? _expandedDate;

  /// Hari bentrok pertama dibuka sekali saja (mockup 15), supaya penyebab
  /// bentrok dan kontrol "Atur ulang" langsung terlihat.
  bool _conflictOpened = false;

  @override
  void initState() {
    super.initState();
    _openFirstConflict();
  }

  void _openFirstConflict() {
    if (_conflictOpened || widget.conflicts.isEmpty) {
      return;
    }
    _conflictOpened = true;
    final List<String> dates = widget.conflicts.keys.toList()..sort();
    _expandedDate = dates.first;
  }

  @override
  void didUpdateWidget(SplitPreviewView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final String? open = _expandedDate;
    if (open != null &&
        !widget.preview.items.any((SplitItem i) => i.date == open)) {
      // Hari yang terbuka dihapus atau dipindah: tutup.
      _expandedDate = null;
    }
    _openFirstConflict();
  }

  void _toggle(String date) {
    setState(() => _expandedDate = _expandedDate == date ? null : date);
  }

  /// Hari bersama hari istirahat, menurut tanggal. Hari istirahat yang
  /// tanggalnya dipakai sebuah hari diabaikan.
  List<_Entry> _entries() {
    final List<SplitItem> items = widget.preview.items;
    final Set<String> used = <String>{for (final SplitItem i in items) i.date};
    final List<_Entry> entries = <_Entry>[
      for (int i = 0; i < items.length; i++) _Entry(items[i].date, index: i),
      for (final String date in widget.result.skippedDates)
        if (!used.contains(date)) _Entry(date),
    ]..sort((_Entry a, _Entry b) => a.date.compareTo(b.date));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final SplitPreview preview = widget.preview;
    final List<SplitItem> items = preview.items;
    final List<_Entry> entries = _entries();
    final String? error = widget.applyError;
    final int? shortfall = widget.result.estimateShortfallMinutes;
    int minutesSum = 0;
    for (final SplitItem item in items) {
      minutesSum += item.minutes;
    }
    final int perDay = items.isEmpty ? 0 : (minutesSum / items.length).round();

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(space.screenPadding),
            children: <Widget>[
              SplitSummaryPanel(
                days: items.length,
                perDayMinutes: perDay,
                aiText: widget.result.aiText,
              ),
              // Jumlah menit rencana tetap selama pratinjau disunting
              // (porsi hanya membagi ulang `totalMinutes`), jadi kekurangan
              // dari server tetap benar.
              if (shortfall != null) ...<Widget>[
                SizedBox(height: space.md),
                SplitShortfallCard(
                  key: const Key('split_preview_shortfall'),
                  planMinutes: preview.totalMinutes,
                  estimateMinutes: preview.totalMinutes + shortfall,
                  actionKey: const Key('split_preview_add_time'),
                  actionLabel: AppTexts.splitShortfallAddTime,
                  onAction: widget.applying ? null : widget.onEdit,
                ),
              ],
              SizedBox(height: space.md),
              Text(AppTexts.splitPreviewIntro, style: text.body),
              SizedBox(height: space.md),
              for (int e = 0; e < entries.length; e++)
                SplitTimelineRow(
                  isFirst: e == 0,
                  isLast: e == entries.length - 1,
                  muted: entries[e].index == null,
                  icon: entries[e].index == null ? RbIcons.sleep : null,
                  alert: _alert(entries[e]),
                  child: _card(entries[e]),
                ),
              SizedBox(height: space.sm),
              // Status total hanya tampil bila belum 100%, dengan ikon dan
              // teks, bukan warna saja (RULE-P052); mockup 15 tidak memuat
              // baris "Total 100%" (`[Assumption]`, OQ-P98c).
              if (!preview.isBalanced) ...<Widget>[
                Semantics(
                  liveRegion: true,
                  child: Row(
                    key: const Key('split_total'),
                    children: <Widget>[
                      const Icon(RbIcons.info),
                      SizedBox(width: space.sm),
                      Expanded(
                        child: Text(
                          AppTexts.splitTotalOff(
                            preview.totalPercent,
                            preview.difference,
                          ),
                          style: text.body,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: space.xs),
                Text(AppTexts.splitTotalHint, style: text.small),
                if (items.length > 1)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: const Key('split_even'),
                      onPressed: widget.onEvenOut,
                      child: const Text(AppTexts.splitEvenOut),
                    ),
                  ),
              ],
              SizedBox(height: space.sm),
              Text(
                AppTexts.splitMethodNote,
                key: const Key('split_method_note'),
                style: text.small.copyWith(color: colors.textSecondary),
              ),
              SizedBox(height: space.xs),
              Text(
                AppTexts.splitQuotaLeft(widget.result.remainingToday),
                key: const Key('split_quota'),
                style: text.small.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: colors.card,
            boxShadow: RbShadow.navBar(colors),
          ),
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.md,
            space.screenPadding,
            space.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (error != null) ...<Widget>[
                ErrorAlert(icon: RbIcons.info, message: error),
                SizedBox(height: space.sm),
              ],
              FilledButton(
                key: const Key('split_apply'),
                onPressed: (preview.isBalanced && !widget.applying)
                    ? widget.onApply
                    : null,
                child: const Text(AppTexts.splitApply),
              ),
              TextButton(
                key: const Key('split_edit'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.primary,
                  textStyle: text.button,
                ),
                onPressed: widget.applying ? null : widget.onEdit,
                child: const Text(AppTexts.splitRearrange),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(_Entry entry) {
    final int? i = entry.index;
    if (i == null) {
      return SplitRestDayCard(date: entry.date, now: widget.now);
    }
    final SplitPreview preview = widget.preview;
    return DayPlanCard(
      index: i,
      item: preview.items[i],
      now: widget.now,
      expanded: _expandedDate == entry.date,
      onToggle: () => _toggle(entry.date),
      canStepUp: preview.canStep(i, AppConstants.splitPortionStep),
      canStepDown: preview.canStep(i, -AppConstants.splitPortionStep),
      canRemove: preview.canRemoveDay,
      onStep: (int delta) => widget.onStep(i, delta),
      onMove: () => widget.onMove(i),
      onRemove: () => widget.onRemove(i),
      onStart: (String time) => widget.onStart(i, time),
      onEnd: (String time) => widget.onEnd(i, time),
      isDeadline: preview.items[i].date == widget.deadline,
      reminderOffsets: widget.reminderOffsets.toList()..sort(),
      conflict: widget.conflicts[entry.date],
    );
  }

  /// Titik rel merah untuk hari bentrok atau hari tenggat.
  bool _alert(_Entry entry) {
    final int? i = entry.index;
    if (i == null) {
      return false;
    }
    return widget.conflicts.containsKey(entry.date) ||
        widget.preview.items[i].date == widget.deadline;
  }
}

/// Satu baris garis waktu: hari dengan porsi ([index] indeks di
/// `preview.items`) atau hari istirahat ([index] null).
class _Entry {
  const _Entry(this.date, {this.index});

  final String date;
  final int? index;
}
