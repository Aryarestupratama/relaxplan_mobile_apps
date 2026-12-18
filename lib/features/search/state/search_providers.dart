import 'dart:async';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hasil pencarian untuk satu kueri, mengikuti perubahan data lokal. Kueri
/// hanya hidup di memori selama layar Pencarian terbuka.
final searchResultsProvider = Provider.autoDispose
    .family<AsyncValue<TaskListModel>, String>((ref, query) {
      final List<Subtask> subtasks =
          ref.watch(allSubtasksProvider).value ?? const <Subtask>[];
      return ref
          .watch(tasksProvider)
          .whenData(
            (List<Task> tasks) => TaskSearch.filter(
              tasks: tasks,
              subtasks: subtasks,
              query: query,
            ),
          );
    });

/// Semua lampiran berkas yang tidak sedang dihapus (untuk cari nama berkas).
final searchAttachmentsProvider = StreamProvider.autoDispose<List<Attachment>>((
  ref,
) {
  final AppDatabase db = ref.watch(appDatabaseProvider);
  return (db.select(db.attachments)..where(
        (a) => a.transferState.equals(AttachmentTransfer.deleting).not(),
      ))
      .watch();
});

/// Pencarian terakhir, disimpan di perangkat lewat `shared_preferences`
/// (diputuskan founder 2026-12-18, OQ-P103a). Hanya teks kueri, maks. 5;
/// dibuang lewat `clear` dan saat keluar akun.
class RecentSearches extends Notifier<List<String>> {
  static const int _max = 5;

  @override
  List<String> build() =>
      ref
          .read(sharedPreferencesProvider)
          .getStringList(AppConstants.prefRecentSearches) ??
      const <String>[];

  void add(String query) {
    final String q = query.trim();
    if (q.isEmpty) {
      return;
    }
    _save(
      <String>[q, ...state.where((String e) => e != q)].take(_max).toList(),
    );
  }

  void clear() => _save(const <String>[]);

  void _save(List<String> next) {
    state = next;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      next.isEmpty
          ? prefs.remove(AppConstants.prefRecentSearches)
          : prefs.setStringList(AppConstants.prefRecentSearches, next),
    );
  }
}

final NotifierProvider<RecentSearches, List<String>> recentSearchesProvider =
    NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);
