import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Alat pengembangan (hanya tampil di flavor dev): mengisi kategori contoh
/// seperti bawaan server (Schema ENT-P01) agar pemilih kategori dapat diuji
/// sebelum sinkron ada. Kategori bawaan sebenarnya dibuat server pada pull
/// pertama (ADR-P11); tombol ini dihapus saat sinkron (TASK-P031) tersedia
/// (dipertahankan di Beranda pada TASK-P034 agar ubin kategori dapat
/// diuji). Kategori contoh dibuat lewat `CategoryRepository.create`, jadi
/// bersifat kustom dan lokal.
class DevCategorySeedButton extends ConsumerWidget {
  const DevCategorySeedButton({super.key});

  static const List<({String name, String colorKey, String iconKey})> _samples =
      <({String name, String colorKey, String iconKey})>[
        (name: 'Kuliah', colorKey: 'sky', iconKey: 'graduation-cap'),
        (name: 'Organisasi', colorKey: 'lavender', iconKey: 'users'),
        (name: 'Pribadi', colorKey: 'mint', iconKey: 'heart'),
        (name: 'Istirahat dan Kesehatan', colorKey: 'peach', iconKey: 'moon'),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton(
      onPressed: () => _seed(context, ref),
      child: const Text(AppTexts.devSeedCategories),
    );
  }

  Future<void> _seed(BuildContext context, WidgetRef ref) async {
    final List<Category> existing =
        ref.read(categoriesProvider).value ?? const <Category>[];
    if (existing.isEmpty) {
      final repository = ref.read(categoryRepositoryProvider);
      for (final sample in _samples) {
        await repository.create(
          name: sample.name,
          colorKey: sample.colorKey,
          iconKey: sample.iconKey,
        );
      }
    }
    if (!context.mounted) {
      return;
    }
    Snack.show(context, AppTexts.devSeedCategoriesDone);
  }
}
