import 'package:cloud_firestore/cloud_firestore.dart';

/// ================= OWNER MODEL =================

class OwnerModel {
  final String ownerId;
  final String? name;
  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? profileUrl;
  final String? about;
  final String? gstNumber;
  final bool isVerified;

  /// Firestore timestamps
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  /// 🔥 OWNER PROFILE SHOPS (FIELD, NOT COLLECTION)
  final List<O_ProfileShopModel> shops;

  OwnerModel({
    required this.ownerId,
    this.name,
    this.phone,
    this.whatsapp,
    this.email,
    this.profileUrl,
    this.about,
    this.gstNumber,
    this.isVerified = false,
    dynamic createdAt,
    dynamic updatedAt,
    this.shops = const [],
  })  : createdAt = _toTimestamp(createdAt),
        updatedAt = _toTimestamp(updatedAt);

  // ---------------- CONVERTER ----------------

  static Timestamp? _toTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value;
    if (value is int) {
      return Timestamp.fromMillisecondsSinceEpoch(value);
    }
    throw ArgumentError(
      "Invalid timestamp type: ${value.runtimeType}",
    );
  }

  // ---------------- FROM JSON ----------------

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      ownerId: json['ownerId'] ?? "",
      name: json['name'],
      phone: json['phone'],
      whatsapp: json['whatsapp'],
      email: json['email'],
      profileUrl: json['profileUrl'],
      about: json['about'],
      gstNumber: json['gstNumber'],
      isVerified: json['isVerified'] ?? false,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      shops: (json['shops'] as List<dynamic>? ?? [])
          .map((e) => O_ProfileShopModel.fromJson(e))
          .toList(),
    );
  }

  // ---------------- TO JSON ----------------

  Map<String, dynamic> toJson() {
    return {
      "ownerId": ownerId,
      "name": name,
      "phone": phone,
      "whatsapp": whatsapp,
      "email": email,
      "profileUrl": profileUrl,
      "about": about,
      "gstNumber": gstNumber,
      "isVerified": isVerified,
      "createdAt": createdAt ?? FieldValue.serverTimestamp(),
      "updatedAt": updatedAt ?? FieldValue.serverTimestamp(),
      "shops": shops.map((e) => e.toJson()).toList(),
    }..removeWhere((k, v) => v == null);
  }
}

/// ================= OWNER PROFILE SHOP MODEL =================
/// (Stored INSIDE owner document as a FIELD)

class O_ProfileShopModel {
  final String shopId;
  final String name;
  final String imageUrl;
  final DocumentReference shopRef;
  final int productCount;
  final bool isDefault;

  O_ProfileShopModel({
    required this.shopId,
    required this.name,
    required this.imageUrl,
    required this.shopRef,
    required this.productCount,
    required this.isDefault,
  });

  factory O_ProfileShopModel.fromJson(Map<String, dynamic> json) {
    return O_ProfileShopModel(
      shopId: json['shopId'] ?? "",
      name: json['name'] ?? "",
      imageUrl: json['image'] ?? "",
      shopRef: json['shopRef'] as DocumentReference,
      productCount: json['productCount'] ?? 0,
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "shopId": shopId,
      "name": name,
      "image": imageUrl,
      "shopRef": shopRef,
      "productCount": productCount,
      "isDefault": isDefault,
    };
  }
}