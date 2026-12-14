import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('AppChip memanggil onTap dan memberi centang saat terpilih', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        AppChip(
          label: 'Tinggi',
          icon: RbIcons.flag,
          selected: true,
          onTap: () => taps++,
        ),
      ),
    );

    expect(find.byIcon(RbIcons.check), findsOneWidget);
    expect(find.byIcon(RbIcons.flag), findsNothing);
    await tester.tap(find.text('Tinggi'));
    expect(taps, 1);
  });

  testWidgets('AppChip tanpa onTap tidak menjadi tombol', (tester) async {
    await tester.pumpWidget(_wrap(const AppChip(label: 'Info')));
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('AppSegmentedControl melaporkan segmen yang dipilih', (
    tester,
  ) async {
    int? selected = 0;
    await tester.pumpWidget(
      _wrap(
        AppSegmentedControl<int>(
          segments: const <AppSegment<int>>[
            AppSegment<int>(value: 0, label: 'Belum'),
            AppSegment<int>(value: 1, label: 'Dikerjakan'),
          ],
          selected: 0,
          onChanged: (int v) => selected = v,
        ),
      ),
    );

    await tester.tap(find.text('Dikerjakan'));
    expect(selected, 1);
  });

  testWidgets('DateTimePill menampilkan petunjuk dan nonaktif tanpa onTap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const DateTimePill(
          icon: Icons.schedule,
          hint: 'Pilih jam',
          semanticsLabel: 'Pilih jam',
        ),
      ),
    );

    expect(find.text('Pilih jam'), findsOneWidget);
    expect(tester.widget<InkWell>(find.byType(InkWell)).onTap, isNull);
  });

  testWidgets('DateTimePill stretch tanpa panah mengisi lebar (mockup 8)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 300,
          child: DateTimePill(
            icon: Icons.schedule,
            hint: 'Pilih jam',
            semanticsLabel: 'Pilih jam',
            stretch: true,
            showChevron: false,
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(DateTimePill)).width, 300);
    expect(find.byIcon(RbIcons.expand), findsNothing);
  });

  testWidgets('DateTimePill bawaan tetap memakai panah kecil', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DateTimePill(
          icon: Icons.schedule,
          hint: 'Pilih jam',
          semanticsLabel: 'Pilih jam',
        ),
      ),
    );

    expect(find.byIcon(RbIcons.expand), findsOneWidget);
  });

  testWidgets('InputField menampilkan galat dengan ikon dan teks', (
    tester,
  ) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _wrap(
        InputField(
          label: 'Nama',
          controller: controller,
          errorText: 'Wajib diisi',
        ),
      ),
    );

    expect(find.text('Nama'), findsOneWidget);
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(find.byIcon(RbIcons.errorField), findsOneWidget);
  });
}
