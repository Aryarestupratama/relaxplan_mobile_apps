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

/// Baris satu blok waktu pada timeline (SCR-P24, FR-P021, mockup 18): kotak
/// centang, judul dengan pil prioritas, jam dan titik kategori, lalu penanda.
///
/// Makna tidak bergantung pada warna: selalu ada ikon atau teks (RULE-P052).
class TimelineBlockCard extends StatelessWidget {
  const TimelineBlockCard({
    super.key,
    required this.task,
    this.time,
    required this.category,
    required this.onOpen,
    required this.onToggleDone,
    this.conflict = false,
    this.pastBedtime = false,
    this.onReschedule,
    this.divider = true,
  });

  /// Garis pemisah bawah (daftar datar Jadwal bulan).
  final bool divider;

  /// `icon_key` kategori bawaan "Istirahat dan Kesehatan" (Schema ENT-P01).
  static const String restIconKey = 'moon';

  final Task task;

  /// Rentang jam (lihat [rangeOf]); null untuk tugas tanpa jam.
  final String? time;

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

  /// Aksi tautan "Atur ulang" (membuka formulir ubah tugas).
  final VoidCallback? onReschedule;

  /// Rentang jam, mis. "09.00 - 10.30" (hanya jam mulai bila tanpa selesai).
  static String rangeOf(TimeBlock block) {
    final String start = TaskLabels.time(block.start);
    final String? end = block.end;
    return end == null ? start : '$start - ${TaskLabels.time(end)}';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onOpen,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _checkbox(),
              Expanded(child: _content(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String? clock = time;
    final bool rest = category?.iconKey == restIconKey;
    final int? portion = task.portionPercent;
    final List<Widget> marks = _marks(context);

    return Container(
      padding: EdgeInsets.only(
        top: space.md,
        bottom: space.md,
        right: space.sm,
      ),
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: colors.hairline))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: _title(context)),
              if (task.priority != TaskPriority.low) ...<Widget>[
                SizedBox(width: space.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: RbSize.priorityPillMaxWidth,
                  ),
                  child: _priorityPill(context),
                ),
              ],
            ],
          ),
          SizedBox(height: space.xs),
          Wrap(
            spacing: space.md,
            runSpacing: space.xs,
            children: <Widget>[
              if (clock != null)
                _meta(context, clock, icon: rest ? RbIcons.breakTime : null),
              // Kategori istirahat di barisnya sendiri (mockup 18).
              if (rest)
                SizedBox(width: double.infinity, child: _category(context))
              else
                _category(context),
              if (portion != null)
                Semantics(
                  label: AppTexts.portionSemantics(portion),
                  excludeSemantics: true,
                  child: _meta(context, AppTexts.portionValue(portion)),
                ),
            ],
          ),
          if (marks.isNotEmpty) ...<Widget>[
            SizedBox(height: space.xs),
            Wrap(spacing: space.md, runSpacing: space.xs, children: marks),
          ],
          ..._rescheduleLink(),
        ],
      ),
    );
  }

  Widget _priorityPill(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String label = TaskLabels.priority(task.priority);
    return Semantics(
      label: AppTexts.priorityChipSemantics(label),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: space.sm, vertical: space.xs),
        decoration: BoxDecoration(
          borderRadius: RbRadius.pill,
          color: colors.tint,
        ),
        child: _meta(
          context,
          label,
          icon: RbIcons.flagFilled,
          iconColor: colors.priorityStrip(task.priority),
        ),
      ),
    );
  }

  /// Ikon atau titik kecil diikuti teks keterangan.
  Widget _meta(
    BuildContext context,
    String label, {
    IconData? icon,
    Color? iconColor,
    Color? dot,
    Color? ink,
  }) {
    final colors = context.rbColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(
            icon,
            size: RbSize.iconTiny,
            color: iconColor ?? ink ?? colors.textSecondary,
          ),
          SizedBox(width: context.rbSpace.xs),
        ],
        if (dot != null) ...<Widget>[
          Container(
            width: RbSize.categoryDot,
            height: RbSize.categoryDot,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          SizedBox(width: context.rbSpace.xs),
        ],
        Flexible(
          child: Text(
            label,
            style: ink == null
                ? context.rbText.caption
                : context.rbText.caption.copyWith(color: ink),
          ),
        ),
      ],
    );
  }

  Widget _category(BuildContext context) {
    final Category? cat = category;
    return _meta(
      context,
      cat?.name ?? AppTexts.noCategory,
      dot: cat == null
          ? context.rbColors.textSecondary
          : context.rbColors.categoryDot(cat.colorKey),
    );
  }

  /// Penanda: bentrok, lewat jam tidur, dan status.
  List<Widget> _marks(BuildContext context) {
    final Color warning = context.rbColors.warning;
    return <Widget>[
      if (conflict)
        Semantics(
          label: AppTexts.conflictSemantics,
          excludeSemantics: true,
          child: _meta(
            context,
            AppTexts.conflict,
            icon: RbIcons.clock,
            ink: warning,
          ),
        ),
      if (pastBedtime)
        Semantics(
          label: AppTexts.pastBedtimeSemantics,
          excludeSemantics: true,
          child: _meta(
            context,
            AppTexts.pastBedtime,
            icon: RbIcons.sleep,
            ink: warning,
          ),
        ),
      if (task.status == TaskStatus.doing)
        _meta(context, TaskLabels.status(task.status), icon: RbIcons.doing),
      if (task.status == TaskStatus.done)
        _meta(context, AppTexts.statusDone, icon: RbIcons.check),
    ];
  }

  Widget _title(BuildContext context, {int maxLines = 2}) {
    final colors = context.rbColors;
    final TextStyle style = context.rbText.body.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        text: task.title,
        children: <InlineSpan>[
          if (task.source == TaskSource.ai)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: EdgeInsets.only(left: context.rbSpace.xs),
                child: Icon(
                  RbIcons.ai,
                  size: RbSize.iconTiny,
                  color: colors.primary,
                  semanticLabel: AppTexts.fromAi,
                ),
              ),
            ),
        ],
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: task.status == TaskStatus.done
          ? style.copyWith(
              decoration: TextDecoration.lineThrough,
              color: colors.textSecondary,
            )
          : style,
    );
  }

  Widget _checkbox() {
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
        label: AppTexts.rescheduleBlockSemantics(task.title),
        excludeSemantics: true,
        onTap: reschedule,
        child: TextButton(
          key: Key('reschedule_${task.id}'),
          onPressed: reschedule,
          child: const Text(AppTexts.rescheduleBlock),
        ),
      ),
    ];
  }
}
