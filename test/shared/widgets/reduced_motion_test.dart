import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/reduced_motion_scope.dart';

Widget _app({required Widget home}) {
  return MaterialApp(
    // iOS dipilih karena transisinya (`CupertinoPageTransition`) mudah dikenali.
    theme: RbTheme.light().copyWith(platform: TargetPlatform.iOS),
    builder: (BuildContext context, Widget? child) =>
        ReducedMotionScope(child: child ?? const SizedBox.shrink()),
    home: home,
  );
}

class _PushButton extends StatelessWidget {
  const _PushButton();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('layar kedua')),
          ),
        ),
        child: const Text('buka'),
      ),
    );
  }
}

void _reduceMotion(WidgetTester tester, {required bool on}) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: on);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  testWidgets('bawaan: transisi layar bergerak', (tester) async {
    _reduceMotion(tester, on: false);
    await tester.pumpWidget(_app(home: const _PushButton()));

    await tester.tap(find.text('buka'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(CupertinoPageTransition), findsWidgets);
  });

  testWidgets('pengurangan gerak: layar baru tanpa transisi', (tester) async {
    _reduceMotion(tester, on: true);
    await tester.pumpWidget(_app(home: const _PushButton()));

    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    expect(find.text('layar kedua'), findsOneWidget);
    expect(find.byType(CupertinoPageTransition), findsNothing);
  });

  testWidgets('pengurangan gerak: sheet langsung di posisi akhir', (
    tester,
  ) async {
    _reduceMotion(tester, on: true);
    await tester.pumpWidget(
      _app(
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () => AppBottomSheet.show<void>(
                context,
                title: 'Judul sheet',
                builder: (_) => const SizedBox(height: 120),
              ),
              child: const Text('buka sheet'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('buka sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final double early = tester.getTopLeft(find.text('Judul sheet')).dy;

    await tester.pumpAndSettle();
    final double settled = tester.getTopLeft(find.text('Judul sheet')).dy;

    expect(early, settled);
  });
}
