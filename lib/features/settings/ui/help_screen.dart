import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Bantuan & umpan balik (mockup): pertanyaan umum yang bisa dibuka dan
/// ditutup, plus dua jalur menghubungi kami. Jalur menghubungi belum
/// berfungsi (OQ-P108); isi jawaban masih naskah awal.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  int? _open = 0;

  static const List<(String, String)> _faq = <(String, String)>[
    (AppTexts.faqAiQ, AppTexts.faqAiA),
    (AppTexts.faqReminderQ, AppTexts.faqReminderA),
    (AppTexts.faqThemeQ, AppTexts.faqThemeA),
    (AppTexts.faqSleepQ, AppTexts.faqSleepA),
    (AppTexts.faqDeleteQ, AppTexts.faqDeleteA),
  ];

  void _soon() => Snack.show(context, AppTexts.settingsSoon);

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;

    Widget faq(int i) {
      final bool open = _open == i;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (i > 0) Divider(height: 1, color: colors.border),
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              key: Key('faq_$i'),
              onTap: () => setState(() => _open = open ? null : i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: space.md,
                    vertical: space.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(child: Text(_faq[i].$1, style: text.h3)),
                      SizedBox(width: space.sm),
                      Icon(
                        open ? RbIcons.chevronUp : RbIcons.chevronDown,
                        size: RbSize.iconSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: EdgeInsets.fromLTRB(
                space.md,
                0,
                space.md,
                space.md,
              ),
              child: Text(_faq[i].$2, style: text.small),
            ),
        ],
      );
    }

    Widget contact(
      Key key,
      IconData icon,
      String title,
      String hint,
      VoidCallback onTap,
    ) =>
        Padding(
          padding: EdgeInsets.only(bottom: space.sm),
          child: SurfaceCard(
            key: key,
            onTap: onTap,
            child: Row(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(space.sm),
                  decoration: BoxDecoration(
                    color: colors.softLavender,
                    borderRadius: BorderRadius.circular(space.sm),
                  ),
                  child: Icon(icon, size: RbSize.iconSmall),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: text.h3),
                      Text(hint, style: text.small),
                    ],
                  ),
                ),
                const Icon(RbIcons.chevronRight, size: RbSize.iconSmall),
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(AppTexts.helpTitle, style: text.h1),
            ),
            SizedBox(height: space.sm),
            Text(AppTexts.helpIntro, style: text.small),
            SizedBox(height: space.lg),
            Semantics(
              header: true,
              child: Text(AppTexts.helpFaqHeading, style: text.h2),
            ),
            SizedBox(height: space.sm),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[for (int i = 0; i < _faq.length; i++) faq(i)],
              ),
            ),
            SizedBox(height: space.lg),
            Semantics(
              header: true,
              child: Text(AppTexts.helpContactHeading, style: text.h2),
            ),
            SizedBox(height: space.sm),
            contact(
              const Key('help_feedback'),
              RbIcons.feedback,
              AppTexts.helpFeedback,
              AppTexts.helpFeedbackHint,
              () => context.push(AppRoutes.feedback),
            ),
            contact(
              const Key('help_email'),
              RbIcons.mail,
              AppTexts.helpEmail,
              AppTexts.helpEmailAddress,
              _soon,
            ),
            SizedBox(height: space.md),
            SurfaceCard(
              color: colors.softLavender,
              child: Text(AppTexts.helpNote, style: text.small),
            ),
          ],
        ),
      ),
    );
  }
}
