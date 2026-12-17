import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/data/category_repository.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/categories/ui/category_icon_box.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Sheet kategori baru atau ubah (mockup 41, FR-P034). Kategori bawaan hanya
/// dapat diganti ikonnya (Schema ENT-P01).
class CategoryFormSheet extends ConsumerStatefulWidget {
  const CategoryFormSheet({super.key, this.category, this.taskCount = 0});

  final Category? category;
  final int taskCount;

  static const List<String> colorKeys = <String>[
    'lavender',
    'sky',
    'mint',
    'peach',
  ];

  static const List<String> iconKeys = <String>[
    'briefcase',
    'book-open',
    'users',
    'heart',
    'coffee',
    'sparkles',
  ];

  static Future<void> show(
    BuildContext context, {
    Category? category,
    int taskCount = 0,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: category == null
          ? AppTexts.categoryNewTitle
          : AppTexts.categoryEditTitle,
      builder: (_) =>
          CategoryFormSheet(category: category, taskCount: taskCount),
    );
  }

  @override
  ConsumerState<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<CategoryFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.category?.name ?? '',
  );
  late String _colorKey =
      widget.category?.colorKey ?? CategoryFormSheet.colorKeys.first;
  late String _iconKey =
      widget.category?.iconKey ?? CategoryFormSheet.iconKeys.first;
  String? _nameError;
  bool _saving = false;

  bool get _isDefault => widget.category?.isDefault ?? false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = AppTexts.categoryNameRequired);
      return;
    }
    setState(() => _saving = true);
    final CategoryRepository repository = ref.read(categoryRepositoryProvider);
    final Category? category = widget.category;
    try {
      if (category == null) {
        await repository.create(
          name: name,
          colorKey: _colorKey,
          iconKey: _iconKey,
        );
      } else {
        await repository.update(
          category.id,
          name: name,
          colorKey: _colorKey,
          iconKey: _iconKey,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object {
      if (mounted) {
        setState(() => _saving = false);
        Snack.show(context, AppTexts.categorySaveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final TextStyle label = text.small.copyWith(color: colors.primary);
    final String name = _name.text.trim();
    // Ikon lama di luar set mockup (mis. topi wisuda) tetap bisa dipilih.
    final String? current = widget.category?.iconKey;
    final List<String> icons = <String>[
      if (current != null &&
          !CategoryFormSheet.iconKeys.contains(current) &&
          AppTexts.categoryIconNames.containsKey(current))
        current,
      ...CategoryFormSheet.iconKeys,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(space.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_isDefault) ...<Widget>[
                  Text(AppTexts.categoryDefaultNote, style: text.small),
                  SizedBox(height: space.sm),
                  Text(widget.category!.name, style: text.h2),
                ] else ...<Widget>[
                  InputField(
                    label: AppTexts.categoryNameLabel,
                    hint: AppTexts.categoryNameHint,
                    controller: _name,
                    errorText: _nameError,
                    textInputAction: TextInputAction.done,
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(60),
                    ],
                    onChanged: (_) => setState(() => _nameError = null),
                  ),
                  SizedBox(height: space.md),
                  Text(AppTexts.categoryColorLabel, style: label),
                  SizedBox(height: space.xs),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double width =
                          (constraints.maxWidth - space.sm) / 2;
                      return Wrap(
                        spacing: space.sm,
                        runSpacing: space.sm,
                        children: <Widget>[
                          for (final String key in CategoryFormSheet.colorKeys)
                            SizedBox(
                              width: width,
                              child: _ColorOption(
                                colorKey: key,
                                selected: key == _colorKey,
                                onTap: () => setState(() => _colorKey = key),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
                SizedBox(height: space.md),
                Text(AppTexts.categoryIconLabel, style: label),
                SizedBox(height: space.xs),
                Wrap(
                  spacing: space.xs,
                  runSpacing: space.xs,
                  children: <Widget>[
                    for (final String key in icons)
                      _IconOption(
                        iconKey: key,
                        selected: key == _iconKey,
                        onTap: () => setState(() => _iconKey = key),
                      ),
                  ],
                ),
                SizedBox(height: space.md),
                Text(AppTexts.categoryPreviewLabel, style: label),
                SizedBox(height: space.xs),
                SurfaceCard(
                  key: const Key('category_preview'),
                  child: Row(
                    children: <Widget>[
                      CategoryIconBox(colorKey: _colorKey, iconKey: _iconKey),
                      SizedBox(width: space.md),
                      Expanded(
                        child: Text(
                          name.isEmpty ? AppTexts.categoryNameLabel : name,
                          style: text.body,
                        ),
                      ),
                      SizedBox(width: space.sm),
                      Text(
                        AppTexts.categoriesTaskCount(widget.taskCount),
                        style: text.small.copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(space.screenPadding),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('category_save'),
              onPressed: _saving ? null : _save,
              child: const Text(AppTexts.categorySave),
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.colorKey,
    required this.selected,
    required this.onTap,
  });

  final String colorKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final colors = context.rbColors;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? colors.softLavender : colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: RbRadius.input,
            side: BorderSide(color: selected ? colors.primary : colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('category_color_$colorKey'),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.all(space.sm),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: RbSize.iconSmall,
                      height: RbSize.iconSmall,
                      decoration: BoxDecoration(
                        color: colors.categoryBackground(colorKey),
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.categoryDot(colorKey)),
                      ),
                    ),
                    SizedBox(width: space.sm),
                    Expanded(
                      child: Text(
                        AppTexts.categoryColorNames[colorKey]!,
                        style: context.rbText.small,
                      ),
                    ),
                    if (selected)
                      Icon(
                        RbIcons.check,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        label: AppTexts.categoryIconNames[iconKey],
        child: Material(
          color: selected ? colors.softLavender : colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: RbRadius.input,
            side: BorderSide(color: selected ? colors.primary : colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('category_icon_$iconKey'),
            onTap: onTap,
            child: SizedBox(
              width: RbSize.touchTarget,
              height: RbSize.touchTarget,
              child: Icon(
                RbIcons.category(iconKey),
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
