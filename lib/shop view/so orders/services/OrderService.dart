import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/OrderModel.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// SAVE NEW ORDER → in /orders
  Future<void> createOrder(OrderModel order) async {
    final basePath =
        order.shopAddress.firestoreShopCollectionPath; // India/Telangana/.../shops

    final orderPath = "$basePath/${order.shopId}/orders/${order.orderId}";

    await _db.doc(orderPath).set(order.toJson());
  }

  /// MOVE TO ready_to_delivery
  Future<void> markAsReady(OrderModel order) async {
    final basePath = order.shopAddress.firestoreShopCollectionPath;

    final oldPath =
        "$basePath/${order.shopId}/orders/${order.orderId}";

    final newPath =
        "$basePath/${order.shopId}/ready_to_delivery/${order.orderId}";

    final data = order.toJson();

    await _db.doc(newPath).set(data);
    await _db.doc(oldPath).delete();
  }

  /// MOVE TO delivered
  Future<void> markAsDelivered(OrderModel order) async {
    final basePath = order.shopAddress.firestoreShopCollectionPath;

    final oldPath =
        "$basePath/${order.shopId}/ready_to_delivery/${order.orderId}";

    final newPath =
        "$basePath/${order.shopId}/delivered/${order.orderId}";

    final data = order.toJson();

    await _db.doc(newPath).set(data);
    await _db.doc(oldPath).delete();
  }

  /// GET LIVE ORDERS
  Stream<List<OrderModel>> listenOrders(String shopPath) {
    return _db
        .collection("$shopPath/orders")
        .snapshots()
        .map((snap) => snap.docs
        .map((d) => OrderModel.fromJson(d.data()))
        .toList());
  }
}