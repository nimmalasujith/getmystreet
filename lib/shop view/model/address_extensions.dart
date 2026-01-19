import 'package:getmystreet/shop view/model/shop address model.dart';

extension ShopAddressPathExt on ShopAddressModel {
  /// India/Telangana/Rangareddy/Hyderabad
  String get firestoreCityPath {
    final c = country.replaceAll(" ", "");
    final s = state.replaceAll(" ", "");
    final d = (district ?? "").replaceAll(" ", "");
    final ci = city.replaceAll(" ", "");
    return "$c/$s/$d/$ci";
  }

  /// India/Telangana/Rangareddy/Hyderabad/shops
  String get firestoreShopCollectionPath {
    return "$firestoreCityPath/shops";
  }
}