import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/auth/ui/splash_screen.dart';
import 'package:relaxplan/shared/widgets/app_logo.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: RbTheme.light(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('AppLogo memakai aset merek dan ukuran yang diminta', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const AppLogo(size: 64)));

    final Image image = tester.widget<Image>(find.byKey(const Key('app_logo')));
    expect(image.width, 64);
    expect(image.height, 64);
    expect((image.image as ResizeImage).imageProvider, isA<AssetImage>());
    expect(
      ((image.image as ResizeImage).imageProvider as AssetImage).assetName,
      AppLogo.asset,
    );
  });

  testWidgets('AppLogo dekoratif tanpa label, terbaca bila diberi label', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const AppLogo()));
    expect(
      tester
          .widget<Image>(find.byKey(const Key('app_logo')))
          .excludeFromSemantics,
      isTrue,
    );

    await tester.pumpWidget(_wrap(const AppLogo(label: 'Relaxplan')));
    expect(
      tester.widget<Image>(find.byKey(const Key('app_logo'))).semanticLabel,
      'Relaxplan',
    );
  });

  testWidgets('Splash menampilkan logo dan nama', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: RbTheme.light(), home: const SplashScreen()),
    );
    expect(find.byKey(const Key('app_logo')), findsOneWidget);
    expect(find.text('Relaxplan'), findsOneWidget);
  });
}
