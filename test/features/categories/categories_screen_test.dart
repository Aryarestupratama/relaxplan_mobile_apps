import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/categories/data/category_repository.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/categories/ui/categories_screen.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

import '../../a11y/a11y_helpers.dart';

class _FakeRepository implements CategoryRepository {
  final List<String> created = <String>[];

  @override
  Future<String> create({
    required String name,
    required String colorKey,
    required String iconKey,
  }) async {
    created.add('$name|$colorKey|$iconKey');
    return 'baru';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Category _category(String id, String name, {bool isDefault = false}) {
  return Category(
    id: id,
    name: name,
    colorKey: 'sky',
    iconKey: 'graduation-cap',
    sortOrder: 0,
    isDefault: isDefault,
    createdAt: '2026-12-17T00:00:00.000Z',
    updatedAt: '2026-12-17T00:00:00.000Z',
    isDeleted: false,
  );
}

Widget _app(_FakeRepository repository) => ProviderScope(
  overrides: [
    categoryRepositoryProvider.overrideWithValue(repository),
    categoriesProvider.overrideWith(
      (ref) => Stream<List<Category>>.value(<Category>[
        _category('a', 'Kuliah', isDefault: true),
        _category('b', 'Magang'),
      ]),
    ),
    tasksProvider.overrideWith((ref) => Stream<List<Task>>.value(<Task>[])),
  ],
  child: MaterialApp(theme: RbTheme.light(), home: const CategoriesScreen()),
);

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('menampilkan daftar; Hapus hanya untuk kategori kustom', (
    tester,
  ) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_app(_FakeRepository()));
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.categoriesTitle), findsOneWidget);
    expect(find.text(AppTexts.categoryDefaultChip), findsOneWidget);
    expect(find.text(AppTexts.categoriesTaskCount(0)), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('category_menu_a')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.categoryDeleteAction), findsNothing);
    await tester.tap(find.text(AppTexts.categoryEditAction));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.categoryDefaultNote), findsOneWidget);
  });

  testWidgets('membuat kategori baru dari sheet; nama wajib', (tester) async {
    _useTallScreen(tester);
    final _FakeRepository repository = _FakeRepository();
    await tester.pumpWidget(_app(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('category_new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category_save')));
    await tester.pump();
    expect(find.text(AppTexts.categoryNameRequired), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Lomba');
    await tester.tap(find.byKey(const Key('category_color_mint')));
    await tester.tap(find.byKey(const Key('category_icon_coffee')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('category_save')));
    await tester.pumpAndSettle();

    expect(repository.created, <String>['Lomba|mint|coffee']);
    expect(find.text(AppTexts.categoryNewTitle), findsNothing);
  });

  testWidgets('aksesibilitas: teks 200%, tanpa overflow', (tester) async {
    useNarrowScreenWithLargeText(tester);
    await tester.pumpWidget(_app(_FakeRepository()));
    await tester.pumpAndSettle();
    await expectAccessibleTargets(tester);

    await tester.tap(find.byKey(const Key('category_new')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
