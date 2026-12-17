import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_picker.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/attachments/ui/task_attachments_sheet.dart';

class _FakePicker implements AttachmentPicker {
  _FakePicker(this.files);

  final List<PickedAttachment> files;

  @override
  Future<List<PickedAttachment>> pick() async => files;

  @override
  Future<void> clearTemporaryFiles() async {}
}

void main() {
  group('AttachmentStaging.check', () {
    AttachmentProblem? check(String name, int size, int count) =>
        AttachmentStaging.check(
          name: name,
          sizeBytes: size,
          currentCount: count,
          maxBytes: 100,
          maxCount: 3,
        );

    test('menolak tipe, kosong, besar, dan batas jumlah', () {
      expect(check('a.exe', 10, 0), AttachmentProblem.unsupportedType);
      expect(check('a.pdf', 0, 0), AttachmentProblem.empty);
      expect(check('a.pdf', 101, 0), AttachmentProblem.tooLarge);
      expect(check('a.pdf', 10, 3), AttachmentProblem.limitReached);
      expect(check('a.XLSX', 10, 2), isNull);
    });
  });

  test('AttachmentLabels.size', () {
    expect(AttachmentLabels.size(250 * 1024), '250 KB');
    expect(AttachmentLabels.size(1024 * 1024 + 1), '1,0 MB');
  });

  testWidgets('memilih, menolak, dan menghapus berkas', (tester) async {
    AttachmentSelection? result;
    final picker = _FakePicker(<PickedAttachment>[
      (path: '/tmp/a.xlsx', name: 'a.xlsx', sizeBytes: 2048),
      (path: '/tmp/b.exe', name: 'b.exe', sizeBytes: 10),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [attachmentPickerProvider.overrideWithValue(picker)],
        child: MaterialApp(
          theme: RbTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showTaskAttachmentsSheet(
                    context,
                    existing: const [],
                    selection: const AttachmentSelection(),
                  );
                },
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task_attachments_pick_file')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task_attachment_staged_0')), findsOneWidget);
    expect(find.byKey(const Key('task_attachments_problem')), findsOneWidget);

    await tester.tap(find.byKey(const Key('task_attachments_done')));
    await tester.pumpAndSettle();
    expect(result?.staged.single.name, 'a.xlsx');
  });
}
