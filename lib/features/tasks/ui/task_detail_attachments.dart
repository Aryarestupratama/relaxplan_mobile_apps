import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/ui/attachment_list_section.dart';

/// Bagian "Lampiran" di Detail tugas (mockup 12). Menambah lampiran lewat
/// formulir Ubah tugas.
class TaskDetailAttachments extends StatelessWidget {
  const TaskDetailAttachments({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return AttachmentsListSection(
      key: const Key('task_detail_attachments'),
      ownerType: AttachmentOwner.task,
      ownerId: taskId,
      trailingGap: context.rbSpace.lg,
      detailStyle: true,
    );
  }
}
