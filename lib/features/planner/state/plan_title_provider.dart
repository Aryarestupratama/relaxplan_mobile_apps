import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';

/// Judul rencana AI menurut ID ("Bagian dari: ..." di Detail tugas).
final planTitleProvider = StreamProvider.family<String?, String>(
  (ref, id) => ref.watch(planRepositoryProvider).watchTitle(id),
);
