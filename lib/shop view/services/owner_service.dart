import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../model/owner_model.dart';
import '../model/shop model.dart';


import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';



class SOService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ---------------- OWNER ----------------

  Future<OwnerModel?> getOwner(String ownerId) async {
    final doc =
    await _fs.collection("shop_owner_profiles").doc(ownerId).get();
    if (!doc.exists) return null;
    return OwnerModel.fromJson(doc.data()!);
  }

  Future<void> saveOwner(OwnerModel owner) async {
    await _fs
        .collection("shop_owner_profiles")
        .doc(owner.ownerId)
        .set(owner.toJson(), SetOptions(merge: true));
  }

  Future<String?> uploadProfileImage(String ownerId, File file) async {
    final ref =
    _storage.ref().child("owner_profiles/$ownerId/profile.jpg");
    final snap = await ref.putFile(file);
    return snap.ref.getDownloadURL();
  }

  // ---------------- OWNER PROFILE SHOPS ----------------

  /// Get ALL shops from owner profile FIELD
  Future<List<O_ProfileShopModel>> getProfileShops(String ownerId) async {
    final owner = await getOwner(ownerId);
    return owner?.shops ?? [];
  }

  /// Get DEFAULT shop from owner profile FIELD
  Future<O_ProfileShopModel?> getDefaultProfileShop(String ownerId) async {
    final owner = await getOwner(ownerId);
    if (owner == null) return null;

    try {
      return owner.shops.firstWhere((e) => e.isDefault);
    } catch (_) {
      return null;
    }
  }

  /// Set DEFAULT shop (FIELD UPDATE)
  Future<O_ProfileShopModel?> setDefaultProfileShop({
    required String ownerId,
    required String shopId,
  }) async {
    final owner = await getOwner(ownerId);
    if (owner == null) return null;

    final updatedShops = owner.shops.map((shop) {
      return O_ProfileShopModel(
        shopId: shop.shopId,
        name: shop.name,
        imageUrl: shop.imageUrl,
        shopRef: shop.shopRef,
        productCount: shop.productCount,
        isDefault: shop.shopId == shopId,
      );
    }).toList();

    await _fs.collection("shop_owner_profiles").doc(ownerId).update({
      "shops": updatedShops.map((e) => e.toJson()).toList(),
      "updatedAt": FieldValue.serverTimestamp(),
    });

    return updatedShops.firstWhere((e) => e.isDefault);
  }

  // ---------------- ACTUAL SHOP ----------------

  /// Load REAL shop using DocumentReference
  Future<ShopModel?> getShopByRef(DocumentReference ref) async {
    final doc = await ref.get();
    if (!doc.exists) return null;
    return ShopModel.fromJson(doc.data() as Map<String, dynamic>);
  }
}