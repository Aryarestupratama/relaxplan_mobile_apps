import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/settings_tile.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('InputField: label terlihat melekat pada isian untuk TalkBack', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(InputField(label: 'Email', controller: controller)),
    );

    expect(
      tester.getSemantics(find.byType(TextField)).label,
      contains('Email'),
    );
    handle.dispose();
  });

  testWidgets('kontrol dengan excludeSemantics tetap punya aksi ketuk', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            AppChip(label: 'Tinggi', onTap: () {}),
            DateTimePill(
              icon: Icons.event,
              hint: 'Pilih tanggal',
              semanticsLabel: 'Tanggal tenggat',
              onTap: () {},
            ),
            AppSegmentedControl<int>(
              segments: const <AppSegment<int>>[
                AppSegment<int>(value: 0, label: 'Belum'),
                AppSegment<int>(value: 1, label: 'Dikerjakan'),
              ],
              selected: 0,
              onChanged: (int _) {},
            ),
            TaskCheckbox(
              checked: false,
              label: 'Tandai selesai: Laporan',
              onChanged: () {},
            ),
          ],
        ),
      ),
    );

    for (final Finder target in <Finder>[
      find.byType(AppChip),
      find.byType(DateTimePill),
      find.text('Belum'),
      find.byType(TaskCheckbox),
    ]) {
      expect(
        tester.getSemantics(target),
        isSemantics(isButton: true, hasTapAction: true),
      );
    }
    handle.dispose();
  });

  testWidgets('kartu dan baris yang bisa diketuk berperan sebagai tombol', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        Column(
          children: <Widget>[
            SurfaceCard(onTap: () {}, child: const Text('Kartu')),
            SettingsTile(icon: Icons.settings, title: 'Baris', onTap: () {}),
          ],
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Kartu')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('Baris')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('EmptyState: judul adalah heading', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const EmptyState(
          icon: Icons.inbox,
          title: 'Belum ada tugas',
          message: 'Mulai dari satu langkah kecil.',
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Belum ada tugas')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });
}
