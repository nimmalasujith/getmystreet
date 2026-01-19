import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../shop view/model/product model.dart';
import '../shop view/model/shop model.dart';
import 'cart_page.dart';


class CartService {
  static final _db = FirebaseFirestore.instance;
  static String uid = FirebaseAuth.instance.currentUser!.uid; // replace with real uid

  static Future<void> addToCart(ProductModel product) async {
    final docId = "${product.shopId}_${product.id}";
    final ref = _db.doc("users/$uid/cart/$docId");

    final snap = await ref.get();
    if (snap.exists) {
      await ref.update({"quantity": FieldValue.increment(1)});
    } else {
      await ref.set({
        "shopId": product.shopId,
        "productId": product.id,
        "name": product.name,
        "price": product.price,
        "image": product.imageUrl,
        "quantity": 1,
        "addedAt": FieldValue.serverTimestamp(),
      });
    }
  }

  static Future<void> addToCartFromShop({
    required String uid,
    required String regionPath,
    required String shopId,
    required ProductModel product,
    required ShopModel shopModel,
  }) async {
    // optionally save shop meta in cart doc for easy checkout (delivery fees, freeLimit)
    final docId = "${shopId}_${product.id}";
    final ref = _db.doc("users/$uid/cart/$docId");

    final snap = await ref.get();
    if (snap.exists) {
      await ref.update({"quantity": FieldValue.increment(1)});
    } else {
      await ref.set({
        "shopId": shopId,
        "shopName": shopModel.name,
        "shopDeliveryFee": shopModel.deliveryFee ?? 0.0,
        "shopFreeLimit": shopModel.minOrderValue ?? 500.0,
        "productId": product.id,
        "name": product.name,
        "price": product.price,
        "image": product.imageUrl,
        "quantity": 1,
        "addedAt": FieldValue.serverTimestamp(),
      });
    }
  }

  static Stream<List<CartItem>> cartStream({String? userId}) {
    final uidToUse = userId ?? uid;
    return _db.collection("users/$uidToUse/cart").snapshots().map((snap) =>
        snap.docs.map((d) => CartItem.fromJson(d.data() as Map<String,dynamic>)).toList()
    );
  }

  static Future<void> clearCartForShop(String shopId) async {
    final uidToUse = uid;
    final q = await _db.collection("users/$uidToUse/cart").where("shopId", isEqualTo: shopId).get();
    final batch = _db.batch();
    for (final doc in q.docs) batch.delete(doc.reference);
    await batch.commit();
  }
  static Stream<List<CartItem>> listenCart() {
    return _db
        .collection("users/$uid/cart")
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => CartItem.fromJson(doc.data()))
        .toList());
  }
}