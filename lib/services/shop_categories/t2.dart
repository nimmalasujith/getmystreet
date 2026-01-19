
import 'package:getmystreet/services/shop_categories/t1.dart';

import '../../category model.dart';

class CategoryLocalService extends LocalCacheService<CategoryModel> {
  @override
  String get cacheKey => 'cached_categories';

  @override
  String get collectionPath => 'categories';

  @override
  CategoryModel fromJson(Map<String, dynamic> json, String id) {
    return CategoryModel.fromJson(json, id);
  }

  @override
  Map<String, dynamic> toJson(CategoryModel model) {
    return {
      'name': model.name,
      'image': model.image,
    };
  }

  @override
  String getId(CategoryModel model) => model.categoryId;
}