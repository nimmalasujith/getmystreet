import 'package:cloud_firestore/cloud_firestore.dart';

import '../shop view/model/product model.dart';
import '../shop view/model/shop model.dart';

class ShopService {
  static Future<List<ShopModel>> fetchShops(String regionPath) async {
    final snap = await FirebaseFirestore.instance
        .collection("regions/$regionPath/shops")
        .get();

    return snap.docs
        .map((doc) => ShopModel.fromJson(doc.data()))
        .toList();
  }

  static Future<List<ProductModel>> fetchRandomProducts(
      String regionPath, String shopId) async {

    final snap = await FirebaseFirestore.instance
        .collection("regions/$regionPath/shops/$shopId/products")
        .limit(3)
        .get();

    return snap.docs
        .map((doc) => ProductModel.fromJson(doc.data()))
        .toList();
  }
}