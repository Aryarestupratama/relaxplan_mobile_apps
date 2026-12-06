import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/categories/data/category_repository.dart';

final Provider<CategoryRepository> categoryRepositoryProvider =
    Provider<CategoryRepository>((ref) {
      return CategoryRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      );
    });

/// Semua kategori yang belum dihapus.
final StreamProvider<List<Category>> categoriesProvider =
    StreamProvider<List<Category>>(
      (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
    );

/// Kategori menurut ID, untuk menampilkan kategori pada kartu tugas.
final Provider<Map<String, Category>> categoryMapProvider =
    Provider<Map<String, Category>>((ref) {
      final List<Category> all =
          ref.watch(categoriesProvider).value ?? const <Category>[];
      return <String, Category>{for (final Category c in all) c.id: c};
    });
