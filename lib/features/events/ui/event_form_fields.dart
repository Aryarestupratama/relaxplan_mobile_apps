import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Judul besar tanpa kotak dengan hitungan huruf di bawah garis.
class EventTitleField extends StatelessWidget {
  const EventTitleField({super.key, required this.controller, this.errorText});

  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? error = errorText;
    final UnderlineInputBorder line = UnderlineInputBorder(
      borderSide: BorderSide(
        color: error == null ? colors.hairline : colors.danger,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          label: AppTexts.eventTitleLabel,
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            style: text.h2,
            decoration: InputDecoration(
              hintText: AppTexts.eventTitleLabel,
              hintStyle: text.h2.copyWith(color: colors.textMuted),
              filled: false,
              contentPadding: EdgeInsets.symmetric(vertical: space.sm),
              border: line,
              enabledBorder: line,
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: error == null ? colors.primary : colors.danger,
                  width: RbSize.borderWidthSelected,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: space.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: error == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: text.small.copyWith(color: colors.danger),
                      ),
                    ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, TextEditingValue value, _) => Text(
                '${value.text.runes.length}/'
                '${AppConstants.fallbackTitleMaxChars}',
                style: text.caption,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Satu baris isian: ikon, label, lalu nilai dengan panah atau [trailing].
class EventFormRow extends StatelessWidget {
  const EventFormRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? shown = value;

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: RbSize.settingsRowHeight,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.hairline)),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: RbSize.iconSmall, color: colors.primary),
              SizedBox(width: space.sm),
              Expanded(child: Text(label, style: text.body)),
              if (shown != null) ...<Widget>[
                SizedBox(width: space.sm),
                Flexible(
                  child: Text(
                    shown,
                    textAlign: TextAlign.end,
                    style: text.small,
                  ),
                ),
                SizedBox(width: space.xs),
                Icon(
                  RbIcons.chevronRight,
                  size: RbSize.iconSmall,
                  color: colors.textSecondary,
                ),
              ],
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak catatan dengan judul berikon dan keterangan di bawahnya.
class EventNoteField extends StatelessWidget {
  const EventNoteField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: RbRadius.input,
      borderSide: BorderSide(color: colors.hairline),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              Icon(
                RbIcons.terms,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
              SizedBox(width: space.sm),
              Text(AppTexts.eventNoteTitle, style: text.body),
            ],
          ),
        ),
        SizedBox(height: space.sm),
        Semantics(
          label: AppTexts.eventNoteLabel,
          child: TextField(
            key: const Key('event_note'),
            controller: controller,
            minLines: 3,
            maxLines: 6,
            style: text.body,
            decoration: InputDecoration(
              hintText: AppTexts.eventNoteHint,
              hintStyle: text.body.copyWith(color: colors.textMuted),
              filled: false,
              contentPadding: EdgeInsets.all(space.md),
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(
                  color: colors.primary,
                  width: RbSize.borderWidthSelected,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: space.xs),
        Text(AppTexts.eventNotePrivacy, style: text.caption),
      ],
    );
  }
}
