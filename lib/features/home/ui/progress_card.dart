import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/shared/widgets/progress_ring.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kartu "Hari ini" (FR-P007, mockup 8 dan 9): "n dari m" tugas selesai,
/// cincin, lalu satu baris keterangan (tugas berikutnya atau kalimat
/// penyemangat).
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.model, required this.footer});

  final TodayModel model;
  final String footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int done = model.dueTodayDone;
    final int total = model.dueTodayTotal;

    final bool allDone = total > 0 && done >= total;

    return _MintOnce(
      allDone: allDone,
      builder: (bool mint) => AnimatedContainer(
        duration: RbMotion.resolve(context, RbMotion.slow),
        curve: RbMotion.appear,
        padding: EdgeInsets.all(space.cardPadding),
        decoration: BoxDecoration(
          color: mint ? colors.softMint : colors.softLavender,
          borderRadius: RbRadius.bubble,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(AppTexts.today, style: text.small),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: done.toDouble()),
                        duration: RbMotion.resolve(context, RbMotion.slow),
                        curve: RbMotion.appear,
                        builder: (BuildContext context, double v, Widget? _) =>
                            Text(
                              AppTexts.homeProgressCount(v.round(), total),
                              style: text.h1,
                            ),
                      ),
                      Text(
                        allDone
                            ? AppTexts.homeAllDone
                            : AppTexts.homeProgressCaption,
                        style: text.small,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: space.lg),
                ProgressRing(
                  trackColor: colors.card,
                  value: model.fraction,
                  percent: model.percent,
                  semanticsLabel: AppTexts.homeProgressSemantics(
                    done,
                    total,
                    model.percent,
                  ),
                ),
              ],
            ),
            SizedBox(height: space.md),
            Container(
              padding: EdgeInsets.all(space.md),
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: RbRadius.card,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (total > 0) ...<Widget>[
                    Icon(
                      RbIcons.clock,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                    SizedBox(width: space.sm),
                  ],
                  Expanded(child: Text(footer, style: text.small)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Latar mint hanya muncul sekali per hari.
class _MintOnce extends StatefulWidget {
  const _MintOnce({required this.allDone, required this.builder});
  final bool allDone;
  final Widget Function(bool mint) builder;

  @override
  State<_MintOnce> createState() => _MintOnceState();
}

class _MintOnceState extends State<_MintOnce> {
  static const String _key = 'home_mint_day';
  bool _mint = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(_MintOnce old) {
    super.didUpdateWidget(old);
    if (widget.allDone != old.allDone) _check();
  }

  Future<void> _check() async {
    if (!widget.allDone) {
      if (_mint) setState(() => _mint = false);
      return;
    }
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_key) == today) return;
      await prefs.setString(_key, today);
    } on Object {
      // Penyimpanan tidak tersedia: tetap tampilkan.
    }
    if (mounted) setState(() => _mint = true);
  }

  @override
  Widget build(BuildContext context) => widget.builder(_mint);
}
