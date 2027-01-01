import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_slides.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_focus_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_rest_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_split_illustration.dart';
import 'package:relaxplan/features/onboarding/ui/onboarding_tasks_illustration.dart';

/// Panel berwarna berisi ilustrasi satu slide Onboarding. Dekoratif, jadi
/// disembunyikan dari pembaca layar dan tidak ikut skala teks. Adegan diputar
/// sekali; pengurangan gerak: langsung tampil utuh. Tinggi diatur pemanggil.
class OnboardingPanel extends StatefulWidget {
  const OnboardingPanel({required this.kind, super.key});

  final OnboardingSlideKind kind;

  @override
  State<OnboardingPanel> createState() => _OnboardingPanelState();
}

class _OnboardingPanelState extends State<OnboardingPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scene = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scene.value = 1;
    } else if (!_started) {
      _scene.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _scene.dispose();
    super.dispose();
  }

  Color _background(RbColors colors) {
    switch (widget.kind) {
      case OnboardingSlideKind.tasks:
        return colors.softLavender;
      case OnboardingSlideKind.split:
        return colors.softSky;
      case OnboardingSlideKind.focus:
        return colors.softMint;
      case OnboardingSlideKind.rest:
        return colors.primary;
    }
  }

  Widget _illustration() {
    switch (widget.kind) {
      case OnboardingSlideKind.tasks:
        return OnboardingTasksIllustration(progress: _scene);
      case OnboardingSlideKind.split:
        return OnboardingSplitIllustration(progress: _scene);
      case OnboardingSlideKind.focus:
        return OnboardingFocusIllustration(progress: _scene);
      case OnboardingSlideKind.rest:
        return OnboardingRestIllustration(progress: _scene);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _background(colors),
          borderRadius: RbRadius.panel,
        ),
        child: Stack(
          children: <Widget>[
            if (widget.kind == OnboardingSlideKind.rest)
              Positioned(
                top: space.lg,
                right: space.lg,
                child: Icon(RbIcons.sleep, color: colors.softLavender),
              ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(RbSize.onboardingPanelInset),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) {
                    return MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: box.maxWidth,
                            child: _illustration(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
