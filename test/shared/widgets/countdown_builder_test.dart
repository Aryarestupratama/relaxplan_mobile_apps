import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/shared/widgets/countdown_builder.dart';

void main() {
  testWidgets('menghitung mundur dari jam dan berhenti di nol', (tester) async {
    DateTime now = DateTime(2026, 12, 6, 10);
    final DateTime until = now.add(const Duration(seconds: 3));

    await tester.pumpWidget(
      MaterialApp(
        home: CountdownBuilder(
          until: until,
          now: () => now,
          builder: (BuildContext context, Duration remaining) =>
              Text('sisa ${remaining.inSeconds}'),
        ),
      ),
    );
    expect(find.text('sisa 3'), findsOneWidget);

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('sisa 2'), findsOneWidget);

    now = now.add(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('sisa 0'), findsOneWidget);

    // Timer sudah berhenti: tidak ada bingkai yang tertunda.
    await tester.pumpAndSettle();
  });

  testWidgets('sudah lewat: langsung nol', (tester) async {
    final DateTime now = DateTime(2026, 12, 6, 10);
    await tester.pumpWidget(
      MaterialApp(
        home: CountdownBuilder(
          until: now.subtract(const Duration(seconds: 5)),
          now: () => now,
          builder: (BuildContext context, Duration remaining) =>
              Text('sisa ${remaining.inSeconds}'),
        ),
      ),
    );
    expect(find.text('sisa 0'), findsOneWidget);
  });
}
