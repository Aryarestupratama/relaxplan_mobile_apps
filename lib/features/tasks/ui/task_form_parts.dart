import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kepala formulir tugas (mockup 10). Ringkas: judul, perbesar, tutup.
/// Penuh: tutup, judul, perkecil.
class TaskFormHeader extends StatelessWidget {
  const TaskFormHeader({
    super.key,
    required this.title,
    required this.full,
    required this.onToggle,
  });

  final String title;
  final bool full;

  /// Null = tanpa tombol perbesar/perkecil (ubah tugas).
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.rbColors.primary;
    final Widget close = IconButton(
      tooltip: AppTexts.close,
      onPressed: () => Navigator.of(context).pop(),
      icon: Icon(RbIcons.close, color: ink),
    );
    final Widget toggle = IconButton(
      key: const Key('task_form_mode_toggle'),
      tooltip: full ? AppTexts.formShrink : AppTexts.formExpand,
      onPressed: onToggle,
      icon: Icon(
        full ? RbIcons.exitFullScreen : RbIcons.fullScreen,
        size: RbSize.iconSmall,
        color: ink,
      ),
    );
    final double edge = context.rbSpace.sm;

    return Padding(
      padding: EdgeInsets.only(
        left: full ? edge : context.rbSpace.screenPadding,
        right: edge,
      ),
      child: Row(
        children: <Widget>[
          if (full) close,
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.rbText.h3),
            ),
          ),
          if (onToggle != null) toggle,
          if (!full) close,
        ],
      ),
    );
  }
}

/// Nama tugas tanpa kotak; besar di mode penuh.
class TaskFormTitleField extends StatelessWidget {
  const TaskFormTitleField({
    super.key,
    required this.controller,
    required this.large,
    required this.autofocus,
    this.errorText,
  });

  final TextEditingController controller;
  final bool large;
  final bool autofocus;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final TextStyle style = large ? context.rbText.h2 : context.rbText.body;
    final InputBorder line = large
        ? InputBorder.none
        : UnderlineInputBorder(borderSide: BorderSide(color: colors.hairline));

    return Semantics(
      label: AppTexts.taskNameLabel,
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        style: style,
        minLines: 1,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: AppTexts.taskNameHint,
          hintStyle: style.copyWith(color: colors.textMuted),
          errorText: errorText,
          errorMaxLines: 3,
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: context.rbSpace.sm),
          border: line,
          enabledBorder: line,
          focusedBorder: line,
        ),
      ),
    );
  }
}

/// Tombol ikon atribut tugas. Terisi ditandai latar lembut dan titik.
class TaskFormIcon extends StatelessWidget {
  const TaskFormIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.soft : colors.card,
        borderRadius: RbRadius.card,
        child: InkWell(
          borderRadius: RbRadius.card,
          onTap: onTap,
          child: SizedBox.square(
            dimension: RbSize.touchTarget,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: RbSize.iconSmall,
                  color: iconColor ?? colors.primary,
                ),
                if (selected)
                  Positioned(
                    top: context.rbSpace.xs,
                    right: context.rbSpace.xs,
                    child: Icon(Icons.circle, size: 6, color: colors.primary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ringkasan isian di bawah deretan ikon (tenggat, ulangi, pengingat).
class TaskFormMeta extends StatelessWidget {
  const TaskFormMeta({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: RbSize.iconSmall, color: context.rbColors.primary),
        SizedBox(width: context.rbSpace.xs),
        Flexible(child: Text(text, style: context.rbText.small)),
      ],
    );
  }
}

/// Baris subtugas yang belum disimpan: seret untuk mengurutkan, ketuk untuk
/// mengelola di sheet Subtugas.
class TaskFormSubtaskRow extends StatelessWidget {
  const TaskFormSubtaskRow({
    super.key,
    required this.index,
    required this.title,
    required this.onTap,
  });

  final int index;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Row(
            children: <Widget>[
              ReorderableDragStartListener(
                index: index,
                child: SizedBox.square(
                  dimension: RbSize.touchTarget,
                  child: Icon(
                    RbIcons.dragHandle,
                    size: RbSize.iconSmall,
                    color: colors.textMuted,
                  ),
                ),
              ),
              Icon(RbIcons.radioOff, color: colors.inputBorder),
              SizedBox(width: context.rbSpace.sm),
              Expanded(
                child: Text(
                  title,
                  style: context.rbText.small.copyWith(color: colors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Baris berkas lampiran dengan tombol buang.
class TaskFormFileRow extends StatelessWidget {
  const TaskFormFileRow({
    super.key,
    required this.name,
    required this.detail,
    required this.onRemove,
    this.icon = RbIcons.terms,
  });

  final String name;
  final String detail;
  final VoidCallback onRemove;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.fromLTRB(space.lg, space.xs, space.xs, space.xs),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: RbRadius.card,
            ),
            child: SizedBox.square(
              dimension: RbSize.touchTarget,
              child: Icon(icon, size: RbSize.iconSmall, color: colors.primary),
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  style: context.rbText.small.copyWith(color: colors.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  detail,
                  style: context.rbText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '${AppTexts.delete}: $name',
            onPressed: onRemove,
            icon: Icon(RbIcons.close, color: colors.primary),
          ),
        ],
      ),
    );
  }
}

/// Pegangan seret mode ringkas (layar penuh tidak memakainya).
class TaskFormDragHandle extends StatelessWidget {
  const TaskFormDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.rbSpace.md),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.rbColors.border,
            borderRadius: RbRadius.pill,
          ),
          child: const SizedBox(
            width: RbSize.dragHandleWidth,
            height: RbSize.dragHandleHeight,
          ),
        ),
      ),
    );
  }
}

/// Kartu putih mode penuh: judul dan jumlah opsional di atas isinya.
/// [divided] memberi garis tipis antar baris.
class TaskFormGroup extends StatelessWidget {
  const TaskFormGroup({
    super.key,
    this.title,
    this.count,
    this.divided = false,
    required this.children,
  });

  final String? title;
  final int? count;
  final bool divided;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String? heading = title;

    return Padding(
      padding: EdgeInsets.only(bottom: space.md),
      child: Material(
        color: colors.card,
        borderRadius: RbRadius.group,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (heading != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    space.lg,
                    space.md,
                    space.lg,
                    space.xs,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            heading,
                            style: context.rbText.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (count != null)
                        Text('$count', style: context.rbText.small),
                    ],
                  ),
                ),
              for (int i = 0; i < children.length; i++) ...<Widget>[
                if (divided && i > 0)
                  Divider(
                    height: 1,
                    indent: space.lg,
                    endIndent: space.lg,
                    color: colors.hairline,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Baris pilihan: ikon, nama, nilai di kanan, dan panah.
class TaskFormOptionRow extends StatelessWidget {
  const TaskFormOptionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  /// Penanda kecil di depan nilai (bendera prioritas, titik kategori).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final TextStyle style = context.rbText.small.copyWith(color: colors.text);
    final Widget? mark = leading;

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.lg,
              vertical: space.xs,
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: RbSize.iconSmall, color: colors.primary),
                SizedBox(width: space.md),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(child: Text(label, style: style)),
                      SizedBox(width: space.sm),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (mark != null) ...<Widget>[
                              mark,
                              SizedBox(width: space.xs),
                            ],
                            Flexible(
                              child: Text(
                                value,
                                style: style,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: space.xs),
                Icon(
                  RbIcons.chevronRight,
                  size: RbSize.iconStatus,
                  color: colors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tautan \"+ Tambah ...\" di kaki kartu.
class TaskFormAddRow extends StatelessWidget {
  const TaskFormAddRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.rbSpace.xs),
        child: TextButton.icon(
          onPressed: onTap,
          icon: const Icon(RbIcons.add, size: RbSize.iconStatus),
          label: Text(
            label,
            style: context.rbText.small.copyWith(
              color: context.rbColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Isi kartu Catatan; ketuk untuk menulis atau mengubah.
class TaskFormNoteRow extends StatelessWidget {
  const TaskFormNoteRow({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
        child: Padding(
          padding: EdgeInsets.fromLTRB(space.lg, space.xs, space.lg, space.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(vertical: space.sm),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        AppTexts.chipNote,
                        style: context.rbText.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      RbIcons.chevronRight,
                      size: RbSize.iconStatus,
                      color: context.rbColors.primary,
                    ),
                  ],
                ),
              ),
              Text(
                text.isEmpty ? AppTexts.formAddNote : text,
                style: context.rbText.small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Catatan belajar tertaut; ketuk untuk mengganti atau melepas.
class TaskFormStudyNoteRow extends StatelessWidget {
  const TaskFormStudyNoteRow({
    super.key,
    required this.topic,
    required this.date,
    required this.onTap,
  });

  final String topic;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.sm),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.soft,
                borderRadius: RbRadius.card,
              ),
              child: SizedBox.square(
                dimension: RbSize.touchTarget,
                child: Icon(
                  RbIcons.noteLink,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    topic,
                    style: context.rbText.small.copyWith(color: colors.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(date, style: context.rbText.caption),
                ],
              ),
            ),
            Icon(
              RbIcons.chevronRight,
              size: RbSize.iconStatus,
              color: colors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
