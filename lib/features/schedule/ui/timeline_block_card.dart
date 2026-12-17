import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Kartu satu blok waktu pada timeline (SCR-P24, FR-P021, mockup 13): latar
/// pastel kategori dengan aksen kiri. Susunannya menurut jenis tugas:
///
/// * hasil AI: chip "Dari AI" dan porsi, kotak centang di kanan atas;
/// * kategori istirahat: ikon kategori di kiri;
/// * lainnya: judul dengan chip kategori;
/// * [compact] (blok dalam kelompok bentrok, mockup 18): tanpa kotak centang,
///   bendera prioritas di kanan.
///
/// Makna tidak bergantung pada warna: selalu ada ikon atau teks (RULE-P052).
class TimelineBlockCard extends StatelessWidget {
  const TimelineBlockCard({
    super.key,
    required this.block,
    required this.category,
    required this.onOpen,
    required this.onToggleDone,
    this.conflict = false,
    this.pastBedtime = false,
    this.compact = false,
    this.onReschedule,
  });

  /// `icon_key` kategori bawaan "Istirahat dan Kesehatan" (Schema ENT-P01).
  static const String restIconKey = 'moon';

  final TimeBlock block;

  /// Kategori tugas; null menampilkan "Tanpa kategori".
  final Category? category;
  final VoidCallback onOpen;
  final VoidCallback onToggleDone;

  /// Blok ini bertumpuk dengan blok lain (FR-P022): chip "Bentrok". Tautan
  /// "Atur ulang" untuk bentrok ada di ringkasan di atas timeline.
  final bool conflict;

  /// Blok ini melewati jam tidur (FR-P022): chip "Lewat jam tidur" (ikon
  /// bulan, teks `warning`, bukan merah) dan tautan "Atur ulang".
  final bool pastBedtime;

  /// Blok dalam kelompok bentrok yang ditumpuk di satu baris jam.
  final bool compact;

  /// Aksi tautan "Atur ulang" (membuka formulir ubah tugas).
  final VoidCallback? onReschedule;

  /// Rentang jam, mis. "09.00 - 10.30" (hanya jam mulai bila tanpa selesai).
  String get rangeText {
    final String start = TaskLabels.time(block.start);
    final String? end = block.end;
    return end == null ? start : '$start - ${TaskLabels.time(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Category? cat = category;

    return Material(
      key: Key('block_${block.task.id}'),
      color: cat == null
          ? colors.surfaceAlt
          : colors.categoryBackground(cat.colorKey),
      borderRadius: RbRadius.card,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onOpen,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: colors.primary,
                  width: RbSize.timelineAccent,
                ),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              space.md,
              space.sm,
              space.sm,
              space.sm,
            ),
            child: _content(context),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final Task task = block.task;
    if (compact) {
      return _compact(context);
    }
    if (task.source == TaskSource.ai) {
      return _fromAi(context);
    }
    if (category?.iconKey == restIconKey) {
      return _rest(context);
    }
    return _standard(context);
  }

  Widget _standard(BuildContext context) {
    final space = context.rbSpace;
    final List<Widget> marks = _markChips(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Wrap: judul panjang mendorong chip kategori ke baris berikutnya.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: space.sm,
          runSpacing: space.xs,
          children: <Widget>[_title(context), _categoryChip(context)],
        ),
        if (marks.isNotEmpty) ...<Widget>[
          SizedBox(height: space.xs),
          Wrap(spacing: space.xs, runSpacing: space.xs, children: marks),
        ],
        Row(
          children: <Widget>[
            Expanded(child: _time(context)),
            _checkbox(),
          ],
        ),
        ..._rescheduleLink(),
      ],
    );
  }

  Widget _fromAi(BuildContext context) {
    final space = context.rbSpace;
    final colors = context.rbColors;
    final int? portion = block.task.portionPercent;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: space.xs,
                runSpacing: space.xs,
                children: <Widget>[
                  _aiChip(context),
                  if (portion != null)
                    AppChip(
                      label: AppTexts.portionValue(portion),
                      semanticsLabel: AppTexts.portionSemantics(portion),
                      background: colors.card,
                      dense: true,
                    ),
                  // Kategori tetap berupa teks, tidak hanya warna latar.
                  _categoryChip(context),
                  ..._markChips(context),
                ],
              ),
              SizedBox(height: space.xs),
              _title(context),
              SizedBox(height: space.xs),
              _time(context),
              ..._rescheduleLink(),
            ],
          ),
        ),
        _checkbox(),
      ],
    );
  }

  Widget _rest(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final Category cat = category!;
    final List<Widget> marks = _markChips(context);
    return Row(
      children: <Widget>[
        Icon(
          RbIcons.category(cat.iconKey),
          size: RbSize.iconSmall,
          color: colors.primary,
          semanticLabel: cat.name,
        ),
        SizedBox(width: space.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _title(context),
              if (marks.isNotEmpty) ...<Widget>[
                SizedBox(height: space.xs),
                Wrap(spacing: space.xs, runSpacing: space.xs, children: marks),
              ],
              _time(context),
              ..._rescheduleLink(),
            ],
          ),
        ),
        _checkbox(),
      ],
    );
  }

  Widget _compact(BuildContext context) {
    final space = context.rbSpace;
    final List<Widget> chips = <Widget>[
      ..._markChips(context),
      if (block.task.source == TaskSource.ai) _aiChip(context),
      // Kategori tetap berupa teks, tidak hanya warna latar (RULE-P052).
      _categoryChip(context),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _title(context),
              SizedBox(height: space.xs),
              _time(context),
              SizedBox(height: space.xs),
              Wrap(spacing: space.xs, runSpacing: space.xs, children: chips),
              ..._rescheduleLink(),
            ],
          ),
        ),
        _priorityFlag(context),
      ],
    );
  }

  /// Bendera prioritas (pengganti kotak centang pada blok bentrok); makna
  /// dibaca lewat label, bukan warna saja (RULE-P052).
  Widget _priorityFlag(BuildContext context) {
    final colors = context.rbColors;
    final String label = TaskLabels.priority(block.task.priority);
    return Padding(
      padding: EdgeInsets.all(context.rbSpace.xs),
      child: Icon(
        RbIcons.flag,
        size: RbSize.iconSmall,
        color: colors.priorityStrip(block.task.priority),
        semanticLabel: AppTexts.priorityChipSemantics(label),
      ),
    );
  }

  Widget _title(BuildContext context, {int maxLines = 2}) {
    final colors = context.rbColors;
    final TextStyle style = context.rbText.body.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Text(
      block.task.title,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: block.task.status == TaskStatus.done
          ? style.copyWith(
              decoration: TextDecoration.lineThrough,
              color: colors.textSecondary,
            )
          : style,
    );
  }

  Widget _time(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      ExcludeSemantics(
        child: Icon(
          RbIcons.clock,
          size: RbSize.iconTiny,
          color: context.rbColors.textSecondary,
        ),
      ),
      SizedBox(width: context.rbSpace.xs),
      Flexible(child: Text(rangeText, style: context.rbText.caption)),
    ],
  );

  Widget _aiChip(BuildContext context) => AppChip(
    label: AppTexts.fromAi,
    icon: RbIcons.ai,
    background: context.rbColors.card,
    dense: true,
  );

  Widget _categoryChip(BuildContext context) {
    final Category? cat = category;
    return AppChip(
      label: cat?.name ?? AppTexts.noCategory,
      icon: cat == null ? RbIcons.uncategorized : RbIcons.category(cat.iconKey),
      background: context.rbColors.card,
      dense: true,
    );
  }

  /// Chip penanda: bentrok, lewat jam tidur, dan status.
  List<Widget> _markChips(BuildContext context) {
    final colors = context.rbColors;
    final Task task = block.task;
    return <Widget>[
      if (conflict)
        AppChip(
          label: AppTexts.conflict,
          icon: RbIcons.clock,
          background: colors.card,
          foreground: colors.warning,
          semanticsLabel: AppTexts.conflictSemantics,
          dense: true,
        ),
      if (pastBedtime)
        AppChip(
          label: AppTexts.pastBedtime,
          icon: RbIcons.sleep,
          background: colors.card,
          foreground: colors.warning,
          semanticsLabel: AppTexts.pastBedtimeSemantics,
          dense: true,
        ),
      if (task.status == TaskStatus.doing)
        AppChip(
          label: TaskLabels.status(task.status),
          icon: RbIcons.doing,
          background: colors.card,
          dense: true,
        ),
      if (task.status == TaskStatus.done)
        AppChip(
          label: AppTexts.statusDone,
          icon: RbIcons.check,
          background: colors.card,
          dense: true,
        ),
    ];
  }

  Widget _checkbox() {
    final Task task = block.task;
    final bool isDone = task.status == TaskStatus.done;
    return TaskCheckbox(
      checked: isDone,
      label: isDone
          ? AppTexts.markNotDone(task.title)
          : AppTexts.markDone(task.title),
      onChanged: onToggleDone,
    );
  }

  List<Widget> _rescheduleLink() {
    final VoidCallback? reschedule = onReschedule;
    if (!pastBedtime || reschedule == null) {
      return const <Widget>[];
    }
    return <Widget>[
      Semantics(
        button: true,
        label: AppTexts.rescheduleBlockSemantics(block.task.title),
        excludeSemantics: true,
        onTap: reschedule,
        child: TextButton(
          key: Key('reschedule_${block.task.id}'),
          onPressed: reschedule,
          child: const Text(AppTexts.rescheduleBlock),
        ),
      ),
    ];
  }
}
