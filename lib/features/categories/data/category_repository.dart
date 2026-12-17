import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/categories/data/category_sync_mapper.dart';
import 'package:relaxplan/features/tasks/data/task_sync_mapper.dart';

/// Kategori bawaan tidak dapat dihapus (Schema ENT-P01).
class DefaultCategoryException implements Exception {
  const DefaultCategoryException();

  @override
  String toString() => 'DefaultCategoryException';
}

/// Kategori. Kategori bawaan dibuat server pada pull pertama (ADR-P11), jadi
/// tidak ada pengisian awal lokal; tugas tanpa kategori memakai
/// `category_id = null` ("Tanpa kategori").
class CategoryRepository {
  CategoryRepository(
    this._db,
    this._outbox, {
    required this._newId,
    required this._clock,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final String Function() _newId;
  final DateTime Function() _clock;

  String _now() => _clock().toUtc().toIso8601String();

  Stream<List<Category>> watchAll() {
    return (_db.select(_db.categories)
          ..where((c) => c.isDeleted.equals(false))
          ..orderBy(<OrderClauseGenerator<$CategoriesTable>>[
            (c) => OrderingTerm.asc(c.sortOrder),
          ]))
        .watch();
  }

  /// Membuat kategori kustom dan mengembalikan ID-nya.
  Future<String> create({
    required String name,
    required String colorKey,
    required String iconKey,
  }) {
    return _db.transaction(() async {
      final String id = _newId();
      final String now = _now();
      final Expression<int> maxOrder = _db.categories.sortOrder.max();
      final TypedResult row = await (_db.selectOnly(
        _db.categories,
      )..addColumns(<Expression<Object>>[maxOrder])).getSingle();
      await _db
          .into(_db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: id,
              name: name.trim(),
              colorKey: colorKey,
              iconKey: iconKey,
              sortOrder: Value((row.read(maxOrder) ?? -1) + 1),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _enqueueUpsert(id);
      return id;
    });
  }

  /// Mengubah kategori. Pada kategori bawaan hanya ikon yang berubah
  /// (nama dan warna diabaikan; Schema ENT-P01).
  Future<void> update(
    String id, {
    required String name,
    required String colorKey,
    required String iconKey,
  }) {
    return _db.transaction(() async {
      final Category category = await _requireLive(id);
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(
          name: category.isDefault ? const Value.absent() : Value(name.trim()),
          colorKey: category.isDefault ? const Value.absent() : Value(colorKey),
          iconKey: Value(iconKey),
          updatedAt: Value(_now()),
        ),
      );
      await _enqueueUpsert(id);
    });
  }

  /// Menghapus kategori kustom. Tugasnya dipindah ke "Tanpa kategori" lebih
  /// dulu, lalu kategori dihapus (urutan antrean: tugas sebelum kategori).
  Future<void> delete(String id) {
    return _db.transaction(() async {
      final Category category = await _requireLive(id);
      if (category.isDefault) {
        throw const DefaultCategoryException();
      }
      final String now = _now();
      final List<Task> affected =
          await (_db.select(_db.tasks)..where(
                (t) => t.categoryId.equals(id) & t.isDeleted.equals(false),
              ))
              .get();
      for (final Task task in affected) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
          TasksCompanion(categoryId: const Value(null), updatedAt: Value(now)),
        );
        final Task updated = await (_db.select(
          _db.tasks,
        )..where((t) => t.id.equals(task.id))).getSingle();
        await _outbox.enqueue(
          entity: SyncEntity.task,
          op: SyncOp.upsert,
          entityId: task.id,
          data: taskSyncData(updated),
        );
      }
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(
          isDeleted: const Value(true),
          updatedAt: Value(now),
        ),
      );
      await _outbox.enqueue(
        entity: SyncEntity.category,
        op: SyncOp.delete,
        entityId: id,
      );
    });
  }

  /// Menyimpan urutan baru sesuai [ids]; hanya baris yang berpindah yang
  /// ditulis dan diantrekan. Server menerima `sort_order` juga untuk bawaan.
  Future<void> reorder(List<String> ids) {
    return _db.transaction(() async {
      final String now = _now();
      for (int i = 0; i < ids.length; i++) {
        final Category category = await _requireLive(ids[i]);
        if (category.sortOrder == i) {
          continue;
        }
        await (_db.update(
          _db.categories,
        )..where((c) => c.id.equals(category.id))).write(
          CategoriesCompanion(sortOrder: Value(i), updatedAt: Value(now)),
        );
        await _enqueueUpsert(category.id);
      }
    });
  }

  Future<Category> _requireLive(String id) async {
    return (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(id) & c.isDeleted.equals(false))).getSingle();
  }

  Future<void> _enqueueUpsert(String id) async {
    final Category category = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(id))).getSingle();
    await _outbox.enqueue(
      entity: SyncEntity.category,
      op: SyncOp.upsert,
      entityId: id,
      data: categorySyncData(category),
    );
  }
}
