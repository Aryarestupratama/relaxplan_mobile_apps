import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/categories/data/category_repository.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late CategoryRepository categories;
  int counter = 0;
  final DateTime now = DateTime.utc(2026, 12, 6);

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    String id() => 'id-${++counter}';
    outbox = Outbox(db, newId: id, clock: () => now);
    categories = CategoryRepository(db, outbox, newId: id, clock: () => now);
  });
  tearDown(() => db.close());

  Future<void> insertDefault(String id, String name) {
    return db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            name: name,
            colorKey: 'sky',
            iconKey: 'graduation-cap',
            isDefault: const Value(true),
            createdAt: '2026-12-06T00:00:00.000Z',
            updatedAt: '2026-12-06T00:00:00.000Z',
          ),
        );
  }

  test('create menambah kategori kustom di urutan terakhir', () async {
    await insertDefault('def-1', 'Kuliah');
    final String id = await categories.create(
      name: ' Kerja ',
      colorKey: 'mint',
      iconKey: 'heart',
    );
    final List<Category> list = await categories.watchAll().first;
    expect(list.map((Category c) => c.id), <String>['def-1', id]);
    expect(list.last.name, 'Kerja');
    expect(list.last.isDefault, isFalse);
    expect(await outbox.pending(), hasLength(1));
  });

  test('kategori bawaan hanya bisa ganti ikon', () async {
    await insertDefault('def-1', 'Kuliah');
    await categories.update(
      'def-1',
      name: 'Nama baru',
      colorKey: 'peach',
      iconKey: 'moon',
    );
    final Category c = (await categories.watchAll().first).single;
    expect(c.name, 'Kuliah');
    expect(c.colorKey, 'sky');
    expect(c.iconKey, 'moon');
  });

  test('kategori bawaan tidak bisa dihapus', () async {
    await insertDefault('def-1', 'Kuliah');
    await expectLater(
      categories.delete('def-1'),
      throwsA(isA<DefaultCategoryException>()),
    );
  });

  test(
    'hapus kategori kustom memindahkan tugasnya, tugas lebih dulu di antrean',
    () async {
      final String id = await categories.create(
        name: 'Kerja',
        colorKey: 'mint',
        iconKey: 'heart',
      );
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: 't1',
              title: 'Tugas',
              createdAt: '2026-12-06T00:00:00.000Z',
              updatedAt: '2026-12-06T00:00:00.000Z',
              categoryId: Value(id),
            ),
          );

      await categories.delete(id);

      final Task task = await db.select(db.tasks).getSingle();
      expect(task.categoryId, isNull);
      final List<OutboxEntry> queue = await outbox.pending();
      expect(queue.map((OutboxEntry e) => '${e.entity}:${e.op}'), <String>[
        'category:upsert',
        'task:upsert',
        'category:delete',
      ]);
      expect(await categories.watchAll().first, isEmpty);
    },
  );

  test('reorder menyimpan urutan dan mengantrekan yang berpindah', () async {
    await insertDefault('def-1', 'Kuliah');
    final String id = await categories.create(
      name: 'Kerja',
      colorKey: 'mint',
      iconKey: 'briefcase',
    );

    await categories.reorder(<String>[id, 'def-1']);

    final List<Category> list = await categories.watchAll().first;
    expect(list.map((Category c) => c.id), <String>[id, 'def-1']);
    expect(list.map((Category c) => c.sortOrder), <int>[0, 1]);
  });
}
