import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/theme/rb_theme_id.dart';
import 'package:relaxplan/shared/widgets/count_up.dart';
import 'package:relaxplan/shared/widgets/drawn_check.dart';
import 'package:relaxplan/shared/widgets/floating.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/soft_ring.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

Widget _wrap(Widget child, {bool reduced = false}) {
  return MaterialApp(
    theme: RbTheme.light(id: RbThemeId.lavender),
    builder: (BuildContext context, Widget? app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: app!,
    ),
    home: Scaffold(
      body: Align(alignment: Alignment.topLeft, child: child),
    ),
  );
}

double _checkProgress(WidgetTester tester) {
  final CustomPaint paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(DrawnCheck),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as DrawnCheckPainter).progress;
}

SoftRingPainter _ringPainter(WidgetTester tester) {
  final CustomPaint paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(SoftRing),
      matching: find.byType(CustomPaint),
    ),
  );
  return paint.painter! as SoftRingPainter;
}

List<double> _opacities(WidgetTester tester) {
  return tester
      .widgetList<Opacity>(
        find.descendant(
          of: find.byType(Staggered),
          matching: find.byType(Opacity),
        ),
      )
      .map((Opacity o) => o.opacity)
      .toList();
}

void main() {
  group('RbMotion', () {
    testWidgets('reduced mengikuti disableAnimations', (tester) async {
      late bool normal;
      late bool reduced;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext c) {
              normal = RbMotion.reduced(c);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (BuildContext c) {
              reduced = RbMotion.reduced(c);
              return const SizedBox();
            },
          ),
          reduced: true,
        ),
      );
      expect(normal, isFalse);
      expect(reduced, isTrue);
    });

    test('kurva dan durasi sesuai tugas', () {
      expect(RbMotion.appear, Curves.easeOutCubic);
      expect(RbMotion.loop, Curves.easeInOutSine);
      expect(RbMotion.land, Curves.easeOutBack);
      expect(RbMotion.drawnCheck, const Duration(milliseconds: 450));
      expect(RbMotion.countUp, const Duration(milliseconds: 600));
    });
  });

  group('DrawnCheck', () {
    testWidgets('tergambar bertahap lalu haptic dan onCompleted', (
      tester,
    ) async {
      final List<MethodCall> calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      int done = 0;

      await tester.pumpWidget(
        _wrap(
          DrawnCheck(
            delay: const Duration(milliseconds: 100),
            onCompleted: () => done++,
          ),
        ),
      );
      expect(_checkProgress(tester), 0);

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_checkProgress(tester), inExclusiveRange(0, 1));
      expect(done, 0);

      await tester.pump(const Duration(milliseconds: 400));
      expect(_checkProgress(tester), 1);
      expect(done, 1);
      expect(
        calls.where((MethodCall c) => c.method == 'HapticFeedback.vibrate'),
        hasLength(1),
      );
    });

    testWidgets('pengurangan gerak: utuh seketika, tanpa haptic', (
      tester,
    ) async {
      final List<MethodCall> calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      int done = 0;

      await tester.pumpWidget(
        _wrap(DrawnCheck(onCompleted: () => done++), reduced: true),
      );
      expect(_checkProgress(tester), 1);
      await tester.pump();
      expect(done, 1);
      expect(
        calls.where((MethodCall c) => c.method == 'HapticFeedback.vibrate'),
        isEmpty,
      );
    });

    testWidgets('label teks dibaca bila diberikan', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const DrawnCheck(semanticsLabel: 'Selesai'), reduced: true),
      );
      expect(find.bySemanticsLabel('Selesai'), findsOneWidget);
      handle.dispose();
    });
  });

  group('Floating', () {
    const Key childKey = Key('floating-child');
    const Widget child = SizedBox(key: childKey, width: 10, height: 10);

    testWidgets('bergerak sinus dengan amplitudo 4 dp', (tester) async {
      await tester.pumpWidget(_wrap(const Floating(child: child)));
      final double y0 = tester.getTopLeft(find.byKey(childKey)).dy;
      // Seperempat periode (3,2 dtk): puncak.
      await tester.pump(const Duration(milliseconds: 800));
      final double y1 = tester.getTopLeft(find.byKey(childKey)).dy;
      expect(y1 - y0, closeTo(-4, 0.1));
      // Dibongkar tanpa galat (controller di-dispose).
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('enabled false atau pengurangan gerak: diam', (tester) async {
      await tester.pumpWidget(
        _wrap(const Floating(enabled: false, child: child)),
      );
      final double y0 = tester.getTopLeft(find.byKey(childKey)).dy;
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.getTopLeft(find.byKey(childKey)).dy, y0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.pumpWidget(
        _wrap(const Floating(child: child), reduced: true),
      );
      final double y1 = tester.getTopLeft(find.byKey(childKey)).dy;
      await tester.pump(const Duration(milliseconds: 800));
      expect(tester.getTopLeft(find.byKey(childKey)).dy, y1);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('SoftRing', () {
    testWidgets('warna dari token tema dan progres dibatasi 0..1', (
      tester,
    ) async {
      final RbColors colors = RbColors.of(RbThemeId.lavender);
      await tester.pumpWidget(
        _wrap(const SoftRing(progress: 1.5, child: Text('16'))),
      );
      final SoftRingPainter painter = _ringPainter(tester);
      expect(painter.progress, 1);
      expect(painter.trackColor, colors.soft);
      expect(painter.progressColor, colors.primary);
      expect(find.text('16'), findsOneWidget);
    });

    testWidgets('label teks dan progres negatif jadi 0', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(const SoftRing(progress: -1, semanticsLabel: '16 menit tersisa')),
      );
      expect(_ringPainter(tester).progress, 0);
      expect(find.bySemanticsLabel('16 menit tersisa'), findsOneWidget);
      handle.dispose();
    });
  });

  group('Staggered', () {
    const List<Widget> items = <Widget>[Text('a'), Text('b'), Text('c')];

    testWidgets('muncul bergantian lalu semuanya utuh', (tester) async {
      await tester.pumpWidget(_wrap(const Staggered(children: items)));
      expect(_opacities(tester), <double>[0, 0, 0]);

      await tester.pump(const Duration(milliseconds: 300));
      final List<double> mid = _opacities(tester);
      expect(mid.first, greaterThan(mid.last));
      expect(mid.last, greaterThan(0));

      await tester.pump(const Duration(milliseconds: 1000));
      expect(_opacities(tester), <double>[1, 1, 1]);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('c'), findsOneWidget);
    });

    testWidgets('pengurangan gerak: tanpa fade, anak langsung tampil', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const Staggered(children: items), reduced: true),
      );
      expect(_opacities(tester), isEmpty);
      expect(find.text('b'), findsOneWidget);
    });
  });

  group('CountUp', () {
    testWidgets('naik dari 0 ke nilai akhir', (tester) async {
      await tester.pumpWidget(_wrap(const CountUp(value: 9)));
      expect(find.text('0'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('format dan pengurangan gerak', (tester) async {
      await tester.pumpWidget(
        _wrap(CountUp(value: 40, format: (int v) => '$v%'), reduced: true),
      );
      expect(find.text('40%'), findsOneWidget);
    });
  });

  group('LandIn', () {
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(LandIn),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    testWidgets('memudar masuk lalu berhenti', (tester) async {
      await tester.pumpWidget(
        _wrap(const LandIn(child: SizedBox(width: 40, height: 40))),
      );
      expect(opacity(tester), 0);

      await tester.pumpAndSettle();
      expect(opacity(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('pengurangan gerak: langsung utuh', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const LandIn(child: SizedBox(width: 40, height: 40)),
          reduced: true,
        ),
      );
      expect(opacity(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('ProgressBar (P150)', () {
    double value(WidgetTester tester) => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;

    testWidgets('tampilan pertama langsung di nilainya; perubahan bergerak', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 200,
            child: ProgressBar(value: 0.2, semanticsLabel: 'a'),
          ),
        ),
      );
      expect(value(tester), closeTo(0.2, 0.001));

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 200,
            child: ProgressBar(value: 0.8, semanticsLabel: 'a'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      expect(value(tester), inExclusiveRange(0.2, 0.8));

      await tester.pumpAndSettle();
      expect(value(tester), closeTo(0.8, 0.001));
    });

    testWidgets('pengurangan gerak: langsung', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 200,
            child: ProgressBar(value: 0.2, semanticsLabel: 'a'),
          ),
          reduced: true,
        ),
      );
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 200,
            child: ProgressBar(value: 0.8, semanticsLabel: 'a'),
          ),
          reduced: true,
        ),
      );
      await tester.pump();
      expect(value(tester), closeTo(0.8, 0.001));
    });
  });
}
