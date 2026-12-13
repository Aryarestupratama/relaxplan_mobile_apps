import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/notes/ui/notes_screen.dart';

import '../../a11y/a11y_helpers.dart';

Widget _app() {
  return MaterialApp(theme: RbTheme.light(), home: const NotesScreen());
}

void main() {
  testWidgets('menampilkan keadaan Segera hadir tanpa aksi', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.text('Catatan'), findsOneWidget);
    expect(find.text('Segera hadir'), findsOneWidget);
    expect(
      find.text('Tempat untuk catatan belajarmu sedang kami siapkan.'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('aksesibilitas: teks 200% tetap utuh', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await expectAccessibleTargets(tester);
  });
}
