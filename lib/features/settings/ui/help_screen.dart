import 'package:flutter/material.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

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
          if (i > 0) Divider(height: 1, color: colors.hairline),
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              key: Key('faq_$i'),
              onTap: () => setState(() => _open = open ? null : i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: space.sm),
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
              padding: EdgeInsets.only(bottom: space.md),
              child: Text(_faq[i].$2, style: text.small),
            ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(backgroundColor: colors.surfaceAlt),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Staggered(
              duration: RbMotion.appearLong,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(AppTexts.helpTitle, style: text.h1),
                ),
                SizedBox(height: space.sm),
                Text(
                  AppTexts.helpIntro,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
                SizedBox(height: space.lg),
                Semantics(
                  header: true,
                  child: Text(AppTexts.helpFaqHeading, style: text.h3),
                ),
                SizedBox(height: space.sm),
                SurfaceCard(
                  borderColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: space.md),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < _faq.length; i++) faq(i),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
