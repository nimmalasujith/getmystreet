import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/models/address_model.dart';
import 'package:getmystreet/shop%20view/model/shop%20address%20model.dart';

class ShopModel {
  final String shopId;
  final String ownerId;
  final String name;
  final String categoryId;
  final ShopAddressModel address;

  final String? phone;
  final String? whatsapp;
  final String? email;

  final String? description;
  final List<String> images;

  final double rating;
  final int ratingCount;

  final bool homeDelivery;
  final double? deliveryFee;
  final double? minOrderValue;

  final Map<String, dynamic> timings;
  final bool isOpen;
  final Map<String, dynamic> extraFields;

  final bool isVerified;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  ShopModel({
    required this.shopId,
    required this.ownerId,
    required this.name,
    required this.categoryId,
    required this.address,
    this.phone,
    this.whatsapp,
    this.email,
    this.description,
    this.images = const [],
    this.rating = 0.0,
    this.ratingCount = 0,
    this.homeDelivery = false,
    this.deliveryFee,
    this.minOrderValue,
    this.timings = const {},
    this.isOpen = true,
    this.extraFields = const {},
    this.isVerified = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      shopId: json['shopId'] ?? '',
      ownerId: json['ownerId'] ?? '',
      name: json['name'] ?? '',
      categoryId: json['categoryId'] ?? '',
      address: json['address'] != null
          ? ShopAddressModel.fromJson(Map<String, dynamic>.from(json['address'] as Map))
          : ShopAddressModel(
        line1: '',
        area: '',
        city: '',
        state: '',
        country: '',
        pincode: '',
      ),
      phone: json['phone'],
      whatsapp: json['whatsapp'],
      email: json['email'],
      description: json['description'],
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      rating: (json['rating'] ?? 0).toDouble(),
      ratingCount: json['ratingCount'] ?? 0,
      homeDelivery: json['homeDelivery'] ?? false,
      deliveryFee: json['deliveryFee'] != null ? (json['deliveryFee'] as num).toDouble() : null,
      minOrderValue: json['minOrderValue'] != null ? (json['minOrderValue'] as num).toDouble() : null,
      timings: Map<String, dynamic>.from(json['timings'] ?? {}),
      isOpen: json['isOpen'] ?? true,
      extraFields: Map<String, dynamic>.from(json['extraFields'] ?? {}),
      isVerified: json['isVerified'] ?? false,
      isActive: json['isActive'] ?? true,
      createdAt: (json['createdAt'] is int) ? json['createdAt'] : (json['createdAt'] is Timestamp ? (json['createdAt'] as Timestamp).seconds : 0),
      updatedAt: (json['updatedAt'] is int) ? json['updatedAt'] : (json['updatedAt'] is Timestamp ? (json['updatedAt'] as Timestamp).seconds : 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shopId': shopId,
      'ownerId': ownerId,
      'name': name,
      'categoryId': categoryId,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'address': address.toJson(),
      'description': description,
      'images': images,
      'rating': rating,
      'ratingCount': ratingCount,
      'homeDelivery': homeDelivery,
      'deliveryFee': deliveryFee,
      'minOrderValue': minOrderValue,
      'timings': timings,
      'isOpen': isOpen,
      'extraFields': extraFields,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    }..removeWhere((k, v) => v == null);
  }
}