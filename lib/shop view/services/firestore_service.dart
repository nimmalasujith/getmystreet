// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/shop%20view/model/shop%20address%20model.dart';
import 'package:uuid/uuid.dart';

import '../../models/address_model.dart';
import '../model/product model.dart';
import '../model/shop model.dart';


// lib/services/firestore_service.dart
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
// lib/services/firestore_service.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class FirestoreService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // global collections
  final String shopsCollection = 'shops';
  final String productsCollection = 'products';

  FirestoreService();

  String generateId() => const Uuid().v4();

  // ---------------------------
  // Create shop: writes to both
  //  - location-based path (e.g. India/Telangana/.../Hyderabad/shops/{id})
  //  - global 'shops/{id}'
  // ---------------------------
  Future<void> createShop({
    required ShopModel shop,
    required ShopAddressModel address,
  }) async
  {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final shopJson = shop.toJson();

    // ensure createdAt/updatedAt
    shopJson['createdAt'] = shop.createdAt == 0 ? now : shop.createdAt;
    shopJson['updatedAt'] = now;

    // 1) write to nested location-based path
    final path = address.firestoreShopCollectionPath;
    await _fs.collection(path).doc(shop.shopId).set(shopJson);

    // 2) write to global shops collection (store address copy + minimal meta)
    final globalDoc = {
      ...shopJson,
      'address': address.toJson(),
      'locationPath': path, // remember where it lives
    };

    await _fs.collection(shopsCollection).doc(shop.shopId).set(globalDoc);
  }

  Future<void> updateShop({
    required ShopModel shop,
    required ShopAddressModel address,
  }) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final shopJson = shop.toJson();
    shopJson['updatedAt'] = now;

    // update nested
    final path = address.firestoreShopCollectionPath;
    await _fs.collection(path).doc(shop.shopId).set(shopJson, SetOptions(merge: true));

    // update global
    final globalJson = {
      ...shopJson,
      'address': address.toJson(),
      'locationPath': path,
    };
    await _fs.collection(shopsCollection).doc(shop.shopId).set(globalJson, SetOptions(merge: true));
  }

  Future<ShopModel?> getShopGlobal(String shopId) async {
    final doc = await _fs.collection(shopsCollection).doc(shopId).get();
    if (!doc.exists) return null;
    return ShopModel.fromJson({...doc.data()!, 'shopId': doc.id});
  }

  Future<List<ShopModel>> listShopsByOwner(String ownerId) async {
    final q = await _fs.collection(shopsCollection).where('ownerId', isEqualTo: ownerId).get();
    return q.docs.map((d) => ShopModel.fromJson({...d.data(), 'shopId': d.id})).toList();
  }

  // ---------------------------
  // Product operations
  // write product under nested location path (if provided) AND under global shops/{id}/products,
  // and optionally top-level products/{id}
  // ---------------------------
  Future<String?> uploadImage(File file, {required String prefix}) async {
    final id = const Uuid().v4();
    final ref = _storage.ref().child(prefix).child('$id.jpg');
    final snapshot = await ref.putFile(file);
    return snapshot.ref.getDownloadURL();
  }

  Future<void> addProductToShop({
    required String shopId,
    ProductModel? product,
    ShopAddressModel? locationAddress, // optional: if you want to write to location-based products collection
    bool toGlobalProductsCollection = true,
  }) async {
    if (product == null) throw Exception('product cannot be null');

    // 1) save under shops/{shopId}/products
    final shopProductsRef = _fs.collection(shopsCollection).doc(shopId).collection('products');
    await shopProductsRef.doc(product.id).set(product.toJson());

    // 2) also save under top-level products/{id}
    if (toGlobalProductsCollection) {
      await _fs.collection(productsCollection).doc(product.id).set(product.toJson());
    }

    // 3) if locationAddress provided, also write to nested location path:
    if (locationAddress != null) {
      final nestedProductsPath = '${locationAddress.firestoreCityPath}/shops/$shopId/products';
      await _fs.collection(nestedProductsPath).doc(product.id).set(product.toJson());
    }

    // 4) increment counter (transaction) on global shop doc if exists
    final shopRef = _fs.collection(shopsCollection).doc(shopId);
    await _fs.runTransaction((tx) async {
      final snap = await tx.get(shopRef);
      if (!snap.exists) return;
      final current = (snap.data()?['productsCount'] ?? 0) as int;
      tx.update(shopRef, {'productsCount': current + 1});
    });
  }

  Future<ProductModel> prepareAndSaveProduct({
    required String shopId,
    required String name,
    required double price,
    String? barcode,
    String? unit,
    String? brand,
    String? imagePathOrUrl,
    List<String>? tags,
    bool inStock = true,
    bool toGlobalProductsCollection = true,
    ShopAddressModel? locationAddress,
  }) async {
    // fetch shop meta
    final shopDoc = await _fs.collection(shopsCollection).doc(shopId).get();
    if (!shopDoc.exists) throw 'Shop not found';

    final data = shopDoc.data()!;
    final geo = (data['geo'] as Map<String, dynamic>?) ?? {};
    final shopName = data['name'] as String? ?? '';
    final shopRef = shopDoc.reference;
    final geoPoint = geo['geopoint'] is GeoPoint ? geo['geopoint'] as GeoPoint : null;
    final geoHash = geo['geohash'] as String?;
    final fullAddress = data['fullAddress'] as String? ?? data['addressLine'] as String?;

    String? finalImage;
    if (imagePathOrUrl != null && imagePathOrUrl.isNotEmpty) {
      final f = File(imagePathOrUrl);
      if (await f.exists()) {
        finalImage = await uploadImage(f, prefix: 'shop_products/$shopId');
      } else {
        finalImage = imagePathOrUrl;
      }
    }

    final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final id = generateId();

    final product = ProductModel(
      id: id,
      shopId: shopId,
      shopName: shopName,
      shopRef: shopRef,
      geoPoint: geoPoint,
      geoHash: geoHash,
      fullAddress: fullAddress,
      name: name,
      barcode: barcode,
      price: price,
      unit: unit,
      brand: brand,
      imageUrl: finalImage,
      tags: tags,
      inStock: inStock,
      createdAt: now,
      updatedAt: now,
    );

    await addProductToShop(
      shopId: shopId,
      product: product,
      toGlobalProductsCollection: toGlobalProductsCollection,
      locationAddress: locationAddress,
    );

    return product;
  }

  // ---------------------------
  // Streams to support UI
  // ---------------------------

  Stream<List<ProductModel>> streamProductsForShop(String shopId) {
    final ref = _fs.collection(shopsCollection).doc(shopId).collection('products').orderBy('createdAt', descending: true);
    return ref.snapshots().map((snap) => snap.docs.map((d) => ProductModel.fromJson({...d.data(), 'id': d.id})).toList());
  }

  Stream<List<ShopModel>> streamShopsByOwner(String ownerId) {
    final ref = _fs.collection(shopsCollection).where('ownerId', isEqualTo: ownerId);
    return ref.snapshots().map((snap) => snap.docs.map((d) => ShopModel.fromJson({...d.data(), 'shopId': d.id})).toList());
  }

  // convenience: save shop reference inside owner_profiles (owner document)
  Future<void> appendShopToOwner({
    required String ownerId,
    required ShopModel shop,
  }) async {
    final ownerRef = _fs.collection('shop_owner_profiles').doc(ownerId);
    final shopInfo = {
      'shopId': shop.shopId,
      'name': shop.name,
      'image': (shop.images.isNotEmpty ? shop.images.first : null),
      'path': shop.address.firestoreShopCollectionPath,
      'productsCount': 0,
    };
    // push to array
    await ownerRef.set({
      'shops': FieldValue.arrayUnion([shopInfo]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
  Future<void> updateProduct({
    required String shopId,
    required ProductModel product,
    ShopAddressModel? locationAddress,
    bool toGlobalProductsCollection = true,
  }) async {
    final productRef = _fs
        .collection(shopsCollection)
        .doc(shopId)
        .collection("products")
        .doc(product.id);

    await productRef.set(product.toJson(), SetOptions(merge: true));

    if (toGlobalProductsCollection) {
      await _fs.collection(productsCollection)
          .doc(product.id)
          .set(product.toJson(), SetOptions(merge: true));
    }

    if (locationAddress != null) {
      final nestedPath =
          "${locationAddress.firestoreCityPath}/shops/$shopId/products";
      await _fs.collection(nestedPath)
          .doc(product.id)
          .set(product.toJson(), SetOptions(merge: true));
    }
  }
}