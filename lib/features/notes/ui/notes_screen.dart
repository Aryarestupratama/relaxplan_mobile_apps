import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Catatan: tempat sementara sampai Fase 3 (TASK-P072, Design bagian 6).
/// Hanya keadaan kosong "Segera hadir"; belum ada data atau aksi.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: const Text(AppTexts.notesTitle)),
      ),
      body: const Center(
        child: EmptyState(
          icon: RbIcons.navNotes,
          title: AppTexts.notesSoonTitle,
          message: AppTexts.notesSoonMessage,
        ),
      ),
    );
  }
}
