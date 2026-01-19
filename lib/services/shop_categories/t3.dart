
import 'package:getmystreet/services/shop_categories/t1.dart';

import '../../shop view/model/shop model.dart';

class ShopLocalService extends LocalCacheService<ShopModel> {
  @override
  String get cacheKey => 'cached_shops';

  @override
  String get collectionPath => 'shops';

  @override
  ShopModel fromJson(Map<String, dynamic> json, String id) {
    json['shopId'] = id;
    return ShopModel.fromJson(json);
  }

  @override
  Map<String, dynamic> toJson(ShopModel model) {
    return model.toJson();
  }

  @override
  String getId(ShopModel model) => model.shopId;
}