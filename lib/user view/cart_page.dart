import 'package:flutter/material.dart';

import '../shop view/model/shop address model.dart';
import '../shop view/so orders/models/OrderModel.dart';
import 'cart_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_service.dart';
import '../models/address_model.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';



class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> placeOrderForShop({
    required BuildContext context,
    required String shopId,
    required List<CartItem> shopItems,
  }) async
  {
    final db = FirebaseFirestore.instance;

    /// -----------------------------
    /// 1️⃣ DELIVERY ADDRESS (TEMP)
    /// -----------------------------
    /// Later: replace with user-selected address
    final deliveryAddress = AddressModel(
      addressId: "default",
      label: "Home",
      category: "home",
      line1: "Sree Santhoshi Homes",
      area: "Madhapur",
      city: "Hyderabad",
      state: "Telangana",
      country: "India",
      pincode: "500081",
      location: null,
      geoPoint: null,
      geoHash: null,
      shortAddress: "Madhapur",
    );

    /// -----------------------------
    /// 2️⃣ SHOP ADDRESS (TEMP)
    /// -----------------------------
    /// Later: fetch from shop document
    final shopAddress = ShopAddressModel(
      line1: "Shop Address",
      area: "Madhapur",
      city: "Hyderabad",
      state: "Telangana",
      country: "India",
      pincode: "500081",
    );

    /// -----------------------------
    /// 3️⃣ REGION & SHOP REFERENCES
    /// -----------------------------
    /// This MUST match your Firestore structure
    final regionRef = db
        .collection("regions")
        .doc("India")
        .collection("Telangana")
        .doc("Hyderabad");

    final shopRef = regionRef.collection("shops").doc(shopId);

    /// -----------------------------
    /// 4️⃣ CALCULATIONS
    /// -----------------------------
    final subtotal =
    shopItems.fold(0.0, (p, e) => p + e.price * e.quantity);

    final freeLimit = shopItems.first.shopFreeLimit ?? 500.0;
    final deliveryFee =
    subtotal >= freeLimit ? 0.0 : (shopItems.first.shopDeliveryFee ?? 40.0);

    final total = subtotal + deliveryFee;

    /// -----------------------------
    /// 5️⃣ CREATE ORDER
    /// -----------------------------
    final orderId = shopRef.collection("orders_placed").doc().id;

    final order = OrderModel(
      orderId: orderId,
      shopId: shopId,
      ownerId: shopId, // ⚠️ TEMP: replace with real ownerId
      customerId: CartService.uid,

      status: "PLACED",
      paymentStatus: "COD",

      /// 🔥 NEW TIMESTAMP MODEL
      placedAt: Timestamp.now(),

      items: shopItems
          .map(
            (c) => OrderItem(
          productId: c.productId,
          name: c.name,
          quantity: c.quantity,
          price: c.price,
          image: c.image,
        ),
      )
          .toList(),

      subtotal: subtotal,
      deliveryFee: deliveryFee,
      totalAmount: total,

      deliveryAddress: deliveryAddress,
      shopAddress: shopAddress,
    );

    /// -----------------------------
    /// 6️⃣ BATCH WRITE
    /// -----------------------------
    final batch = db.batch();

    // Save order
    final orderRef = shopRef.collection("orders_placed").doc(orderId);
    batch.set(orderRef, order.toJson());

    // Clear cart items for this shop
    for (final i in shopItems) {
      final cartDocId = "${i.shopId}_${i.productId}";
      batch.delete(
        db.doc("users/${CartService.uid}/cart/$cartDocId"),
      );
    }

    await batch.commit();

    /// -----------------------------
    /// 7️⃣ SUCCESS
    /// -----------------------------
    if (context.mounted) {
      Navigator.pushNamed(context, "/order_success");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Cart")),
      body: StreamBuilder<List<CartItem>>(
        stream: CartService.listenCart(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text("Your cart is empty"));
          }

          /// -----------------------------
          /// GROUP BY SHOP
          /// -----------------------------
          final Map<String, List<CartItem>> shops = {};

          for (final item in items) {
            shops.putIfAbsent(item.shopId, () => []);
            shops[item.shopId]!.add(item);
          }

          return ListView(
            children: shops.entries.map((entry) {
              final shopId = entry.key;
              final shopItems = entry.value;

              final subtotal =
              shopItems.fold(0.0, (p, e) => p + e.price * e.quantity);
              final freeLimit = 500.0;
              final deliveryFee = subtotal >= freeLimit ? 0.0 : 40.0;
              final total = subtotal + deliveryFee;

              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Shop: $shopId",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      for (final item in shopItems)
                        ListTile(
                          leading: Image.network(item.image),
                          title: Text(item.name),
                          subtitle:
                          Text("₹${item.price} × ${item.quantity}"),
                        ),

                      const Divider(),

                      Text("Subtotal: ₹$subtotal"),
                      Text("Delivery Fee: ₹$deliveryFee"),
                      Text(
                        "Total: ₹$total",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: ElevatedButton(
                          onPressed: () => placeOrderForShop(
                            context: context,
                            shopId: shopId,
                            shopItems: shopItems,
                          ),
                          child: const Text("Place Order"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class CartItem {
  final String shopId;
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String image;

  // Optional (but recommended)
  final String? shopName;
  final double? shopDeliveryFee;
  final double? shopFreeLimit;

  CartItem({
    required this.shopId,
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.image,
    this.shopName,
    this.shopDeliveryFee,
    this.shopFreeLimit,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      shopId: json['shopId'],
      productId: json['productId'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] ?? 1,
      image: json['image'] ?? "",
      shopName: json['shopName'],
      shopDeliveryFee: json['shopDeliveryFee'] != null
          ? (json['shopDeliveryFee'] as num).toDouble()
          : null,
      shopFreeLimit: json['shopFreeLimit'] != null
          ? (json['shopFreeLimit'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "shopId": shopId,
      "productId": productId,
      "name": name,
      "price": price,
      "quantity": quantity,
      "image": image,
      "shopName": shopName,
      "shopDeliveryFee": shopDeliveryFee,
      "shopFreeLimit": shopFreeLimit,
    }..removeWhere((key, value) => value == null);
  }

  CartItem copyWith({
    String? shopId,
    String? productId,
    String? name,
    double? price,
    int? quantity,
    String? image,
    String? shopName,
    double? shopDeliveryFee,
    double? shopFreeLimit,
  }) {
    return CartItem(
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      image: image ?? this.image,
      shopName: shopName ?? this.shopName,
      shopDeliveryFee: shopDeliveryFee ?? this.shopDeliveryFee,
      shopFreeLimit: shopFreeLimit ?? this.shopFreeLimit,
    );
  }
}