import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/data/link_repository.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Panjang deskripsi di formulir (mockup tautan: "0/80"). Batas data tetap
/// `AppConstants.linkDescriptionMaxChars` (OQ-P88a).
const int linkFormDescriptionMax = 80;

/// Sheet "Simpan tautan" (mockup tautan). [usedCount] adalah jumlah tautan
/// pemilik ini yang sudah ada (tersimpan dan ditampung). Mengembalikan null
/// bila dibatalkan; tidak menulis apa pun (disimpan bersama formulir).
Future<StagedLink?> showLinkFormSheet(
  BuildContext context, {
  required int usedCount,
}) {
  return showModalBottomSheet<StagedLink>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _LinkFormSheet(usedCount: usedCount),
  );
}

class _LinkFormSheet extends StatefulWidget {
  const _LinkFormSheet({required this.usedCount});

  final int usedCount;

  @override
  State<_LinkFormSheet> createState() => _LinkFormSheetState();
}

class _LinkFormSheetState extends State<_LinkFormSheet> {
  final TextEditingController _url = TextEditingController();
  final TextEditingController _description = TextEditingController();
  AttachmentProblem? _problem;

  @override
  void dispose() {
    _url.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Atas ketukan "Tempel" saja (RULE-P031).
  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final String? value = data?.text;
    if (value == null || !mounted) {
      return;
    }
    setState(() {
      _url.text = value.trim();
      _problem = null;
    });
  }

  void _save() {
    final String url = LinkValidator.normalizeUrl(_url.text);
    final String description = _description.text.trim();
    final AttachmentProblem? problem = LinkValidator.check(url, description);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    Navigator.of(context).pop(StagedLink(url: url, description: description));
  }

  String? get _problemText => switch (_problem) {
    null => null,
    AttachmentProblem.descriptionMissing => AppTexts.linkDescriptionMissing,
    _ => AppTexts.linkUrlInvalid,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? problemText = _problemText;
    final int max = AppConstants.linksPerItem;
    final TextStyle label = text.small.copyWith(
      color: colors.text,
      fontWeight: FontWeight.w700,
    );
    final TextStyle input = text.small.copyWith(color: colors.text);
    OutlineInputBorder line(Color color) => OutlineInputBorder(
      borderRadius: RbRadius.card,
      borderSide: BorderSide(color: color),
    );
    final InputDecoration field = InputDecoration(
      filled: true,
      fillColor: colors.surfaceAlt,
      hintStyle: input.copyWith(color: colors.textMuted),
      contentPadding: EdgeInsets.symmetric(
        horizontal: space.md,
        vertical: space.md,
      ),
      border: line(Colors.transparent),
      enabledBorder: line(Colors.transparent),
      focusedBorder: line(colors.primary),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(
              left: space.sm,
              right: space.screenPadding,
            ),
            child: Row(
              children: <Widget>[
                IconButton(
                  key: const Key('link_form_back'),
                  tooltip: AppTexts.back,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(RbIcons.back, color: colors.primary),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(AppTexts.linkSaveTitle, style: text.h3),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(AppTexts.linkFieldLabel, style: label),
                  SizedBox(height: space.xs),
                  TextField(
                    key: const Key('link_form_url'),
                    controller: _url,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    maxLength: AppConstants.linkUrlMaxChars,
                    onChanged: (_) => setState(() => _problem = null),
                    style: input,
                    decoration: field.copyWith(
                      counterText: '',
                      hintText: AppTexts.linkFieldHint,
                      suffixIcon: TextButton(
                        key: const Key('link_form_paste'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(
                            RbSize.touchTarget,
                            RbSize.touchTarget,
                          ),
                        ),
                        onPressed: _paste,
                        child: const Text(AppTexts.linkPaste),
                      ),
                    ),
                  ),
                  SizedBox(height: space.md),
                  Text(AppTexts.linkDescriptionLabel, style: label),
                  SizedBox(height: space.xs),
                  TextField(
                    key: const Key('link_form_description'),
                    controller: _description,
                    textInputAction: TextInputAction.done,
                    maxLength: linkFormDescriptionMax,
                    onChanged: (_) => setState(() => _problem = null),
                    style: input,
                    decoration: field.copyWith(
                      hintText: AppTexts.linkDescriptionHint,
                    ),
                  ),
                  SizedBox(height: space.sm),
                  Text(
                    AppTexts.linkUsage(widget.usedCount, max),
                    style: text.caption,
                  ),
                  if (problemText != null)
                    // Tanpa warna merah (mockup): ikon info dan teks biasa.
                    Semantics(
                      liveRegion: true,
                      container: true,
                      child: Padding(
                        key: const Key('link_form_problem'),
                        padding: EdgeInsets.only(top: space.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              RbIcons.errorField,
                              size: RbSize.iconSmall,
                              color: colors.warning,
                            ),
                            SizedBox(width: space.xs),
                            Expanded(
                              child: Text(problemText, style: text.small),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: colors.hairline),
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.md,
              space.screenPadding,
              space.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TapShrink(
                  child: FilledButton(
                    key: const Key('link_form_save'),
                    onPressed: _save,
                    child: const Text(AppTexts.linkSaveAction),
                  ),
                ),
                TextButton(
                  key: const Key('link_form_cancel'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(RbSize.touchTarget),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(AppTexts.linkCancel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
