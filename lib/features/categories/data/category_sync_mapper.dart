import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `category`.
JsonMap categorySyncData(Category category) {
  return <String, Object?>{
    'name': category.name,
    'color_key': category.colorKey,
    'icon_key': category.iconKey,
    'sort_order': category.sortOrder,
    'is_default': category.isDefault,
    'client_updated_at': category.updatedAt,
  };
}
