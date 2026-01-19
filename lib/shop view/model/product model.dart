// lib/models/product_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String shopId;
  final String? shopName;
  final DocumentReference? shopRef;
  final GeoPoint? geoPoint;
  final String? geoHash;
  final String? fullAddress;
  final String name;
  final String? barcode;
  final double price;
  final String? unit;
  final String? brand;
  final String? imageUrl;
  final List<String>? tags;
  final bool inStock;
  final int createdAt;
  final int updatedAt;

  ProductModel({
    required this.id,
    required this.shopId,
    this.shopName,
    this.shopRef,
    this.geoPoint,
    this.geoHash,
    this.fullAddress,
    required this.name,
    this.barcode,
    required this.price,
    this.unit,
    this.brand,
    this.imageUrl,
    this.tags,
    this.inStock = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? json['productId'] ?? '',
      shopId: json['shopId'] ?? '',
      shopName: json['shopName'],
      shopRef: json['shopRef'] is DocumentReference ? json['shopRef'] as DocumentReference : null,
      geoPoint: json['geoPoint'] is GeoPoint ? json['geoPoint'] as GeoPoint : null,
      geoHash: json['geoHash'],
      fullAddress: json['fullAddress'],
      name: json['name'] ?? '',
      barcode: json['barcode'],
      price: (json['price'] ?? 0).toDouble(),
      unit: json['unit'],
      brand: json['brand'],
      imageUrl: json['imageUrl'],
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      inStock: json['inStock'] ?? true,
      createdAt: (json['createdAt'] is int) ? json['createdAt'] : (json['createdAt'] is Timestamp ? (json['createdAt'] as Timestamp).seconds : 0),
      updatedAt: (json['updatedAt'] is int) ? json['updatedAt'] : (json['updatedAt'] is Timestamp ? (json['updatedAt'] as Timestamp).seconds : 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'shopName': shopName,
      'shopRef': shopRef,
      'geoPoint': geoPoint,
      'geoHash': geoHash,
      'fullAddress': fullAddress,
      'name': name,
      'barcode': barcode,
      'price': price,
      'unit': unit,
      'brand': brand,
      'imageUrl': imageUrl,
      'tags': tags,
      'inStock': inStock,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    }..removeWhere((k, v) => v == null);
  }
}
extension ProductCopy on ProductModel {
  ProductModel copyWith({
    String? id,
    String? shopId,
    String? shopName,
    DocumentReference? shopRef,
    GeoPoint? geoPoint,
    String? geoHash,
    String? fullAddress,
    String? name,
    String? barcode,
    double? price,
    String? unit,
    String? brand,
    String? imageUrl,
    List<String>? tags,
    bool? inStock,
    int? createdAt,
    int? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      shopRef: shopRef ?? this.shopRef,
      geoPoint: geoPoint ?? this.geoPoint,
      geoHash: geoHash ?? this.geoHash,
      fullAddress: fullAddress ?? this.fullAddress,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      tags: tags ?? this.tags,
      inStock: inStock ?? this.inStock,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}