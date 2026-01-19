import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/models/address_model.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../model/shop address model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

/// ================= ORDER MODEL =================

class OrderModel {
  final String orderId;
  final String shopId;
  final String ownerId;
  final String customerId;

  /// 🔥 DELIVERY (LIGHTWEIGHT SNAPSHOT)
  final DeliveryPartnerModel1? deliveryPartner;

  /// 🔁 LEGACY SUPPORT (optional)
  final String? deliveryPartnerId;

  /// STATUS
  final String status; // PLACED | READY_FOR_DELIVERY | IN_TRANSIT | COMPLETED
  final String paymentStatus; // PAID | PENDING | COD

  /// TIMESTAMPS (Firestore)
  final Timestamp placedAt;
  final Timestamp? packedAt;
  final Timestamp? pickedAt;
  final Timestamp? deliveredAt;

  /// LEGACY (optional)
  final Timestamp? expectedDelivery;

  /// ITEMS & AMOUNTS
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double totalAmount;

  /// ADDRESSES
  final AddressModel deliveryAddress;
  final ShopAddressModel shopAddress;

  /// ROUTING
  final int? routeOrder;

  OrderModel({
    required this.orderId,
    required this.shopId,
    required this.ownerId,
    required this.customerId,

    /// 🔥 NEW (preferred)
    this.deliveryPartner,

    /// 🔁 OLD (still accepted)
    this.deliveryPartnerId,

    required this.status,
    required this.paymentStatus,

    /// NEW / OLD TIMESTAMP SUPPORT
    Timestamp? placedAt,
    DateTime? orderTime,
    DateTime? expectedDelivery,

    this.packedAt,
    this.pickedAt,
    this.deliveredAt,

    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.totalAmount,

    required this.deliveryAddress,
    required this.shopAddress,
    this.routeOrder,
  })  : placedAt = placedAt ??
      (orderTime != null
          ? Timestamp.fromDate(orderTime)
          : Timestamp.now()),
        expectedDelivery = expectedDelivery != null
            ? Timestamp.fromDate(expectedDelivery)
            : null;

  // ---------------- TO JSON ----------------

  Map<String, dynamic> toJson() {
    return {
      "orderId": orderId,
      "shopId": shopId,
      "ownerId": ownerId,
      "customerId": customerId,

      // 🔥 Delivery snapshot
      "deliveryPartner": deliveryPartner?.toJson(),

      // 🔁 Legacy (optional)
      "deliveryPartnerId": deliveryPartnerId,

      "status": status,
      "paymentStatus": paymentStatus,

      "timestamps": {
        "placedAt": placedAt,
        "packedAt": packedAt,
        "pickedAt": pickedAt,
        "deliveredAt": deliveredAt,
        "expectedDelivery": expectedDelivery,
      },

      "items": items.map((e) => e.toJson()).toList(),
      "subtotal": subtotal,
      "deliveryFee": deliveryFee,
      "totalAmount": totalAmount,

      "deliveryAddress": deliveryAddress.toJson(),
      "shopAddress": shopAddress.toJson(),

      "routeOrder": routeOrder,
    }..removeWhere((k, v) => v == null);
  }

  // ---------------- FROM JSON ----------------

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final ts = json["timestamps"] ?? {};

    return OrderModel(
      orderId: json["orderId"],
      shopId: json["shopId"],
      ownerId: json["ownerId"],
      customerId: json["customerId"],

      deliveryPartner: json["deliveryPartner"] != null
          ? DeliveryPartnerModel1.fromJson(json["deliveryPartner"])
          : null,

      deliveryPartnerId: json["deliveryPartnerId"],

      status: json["status"],
      paymentStatus: json["paymentStatus"],

      placedAt: ts["placedAt"],
      expectedDelivery: ts["expectedDelivery"] is Timestamp
          ? (ts["expectedDelivery"] as Timestamp).toDate()
          : null,

      packedAt: ts["packedAt"],
      pickedAt: ts["pickedAt"],
      deliveredAt: ts["deliveredAt"],

      items: (json["items"] as List)
          .map((e) => OrderItem.fromJson(e))
          .toList(),

      subtotal: (json["subtotal"] as num).toDouble(),
      deliveryFee: (json["deliveryFee"] as num).toDouble(),
      totalAmount: (json["totalAmount"] as num).toDouble(),

      deliveryAddress: AddressModel.fromJson(json["deliveryAddress"]),
      shopAddress: ShopAddressModel.fromJson(json["shopAddress"]),

      routeOrder: json["routeOrder"],
    );
  }
}

class OrderItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;
  final String image;

  OrderItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
    required this.image,
  });

  Map<String, dynamic> toJson() {
    return {
      "productId": productId,
      "name": name,
      "quantity": quantity,
      "price": price,
      "image": image,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json["productId"],
      name: json["name"],
      quantity: json["quantity"],
      price: (json["price"] as num).toDouble(),
      image: json["image"],
    );
  }
}

class DeliveryPartnerModel1 {
  final String partnerId;

  final String name;
  final int age;

  final String? phone;
  final String? email;
  final String? photoUrl;

  /// Whether this delivery partner was accepted/assigned
  final bool isAssigned;

  DeliveryPartnerModel1({
    required this.partnerId,
    required this.name,
    required this.age,
    this.phone,
    this.email,
    this.photoUrl,
    this.isAssigned = true,
  });

  // ---------------- FROM JSON ----------------

  factory DeliveryPartnerModel1.fromJson(Map<String, dynamic> json) {
    return DeliveryPartnerModel1(
      partnerId: json['partnerId'],
      name: json['name'],
      age: json['age'],
      phone: json['phone'],
      email: json['email'],
      photoUrl: json['photoUrl'],
      isAssigned: json['isAssigned'] ?? true,
    );
  }

  // ---------------- TO JSON ----------------

  Map<String, dynamic> toJson() {
    return {
      "partnerId": partnerId,
      "name": name,
      "age": age,
      "phone": phone,
      "email": email,
      "photoUrl": photoUrl,
      "isAssigned": isAssigned,
    }..removeWhere((k, v) => v == null);
  }
}