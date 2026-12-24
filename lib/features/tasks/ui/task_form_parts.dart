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
    final TextStyle style = large ? context.rbText.h1 : context.rbText.body;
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

/// Judul bagian mode penuh dengan jumlah di kanan.
class TaskFormSectionTitle extends StatelessWidget {
  const TaskFormSectionTitle(this.title, {super.key, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.only(top: space.lg, bottom: space.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: context.rbText.small.copyWith(
                  color: context.rbColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (count != null) Text('$count', style: context.rbText.small),
        ],
      ),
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
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.hairline)),
          ),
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
                Icon(RbIcons.radioOff, color: colors.border),
                SizedBox(width: context.rbSpace.sm),
                Expanded(child: Text(title, style: context.rbText.body)),
              ],
            ),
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
      padding: EdgeInsets.symmetric(vertical: space.xs),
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
                  style: context.rbText.body,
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

/// Bagian bernilai tunggal (Estimasi, Catatan) dengan tombol "Ubah".
class TaskFormValueSection extends StatelessWidget {
  const TaskFormValueSection({
    super.key,
    required this.title,
    required this.value,
    required this.onEdit,
    this.icon,
  });

  final String title;
  final String value;
  final VoidCallback onEdit;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final IconData? leading = icon;
    final Widget edit = TextButton(
      onPressed: onEdit,
      child: const Text(AppTexts.formEdit),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TaskFormSectionTitle(title),
        Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              Icon(
                leading,
                size: RbSize.iconSmall,
                color: context.rbColors.primary,
              ),
              SizedBox(width: context.rbSpace.sm),
            ],
            Expanded(child: Text(value, style: context.rbText.body)),
            if (leading != null) edit,
          ],
        ),
        if (leading == null) edit,
      ],
    );
  }
}
