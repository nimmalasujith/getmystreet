import 'package:cloud_firestore/cloud_firestore.dart';

import '../shop view/so orders/models/OrderModel.dart';
import 'models/delivery_person_model.dart';

class OrderMovementService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  DocumentReference _publicRef(
      String cityPath,
      String shopId,
      String collection,
      String orderId,
      ) {
    return _fs
        .doc("$cityPath/shops/$shopId")
        .collection(collection)
        .doc(orderId);
  }

  /// OWNER → READY
  Future<void> movePlacedToReady({
    required String cityPath,
    required OrderModel order,
  }) async {
    final batch = _fs.batch();

    final placedRef =
    _publicRef(cityPath, order.shopId, "orders_placed", order.orderId);
    final readyRef =
    _publicRef(cityPath, order.shopId, "orders_ready_for_delivery", order.orderId);

    final shopMaster =
    _fs.collection("shops").doc(order.shopId).collection("orders").doc(order.orderId);

    final userOrder =
    _fs.collection("users").doc(order.customerId).collection("orders").doc(order.orderId);

    batch.delete(placedRef);

    batch.set(readyRef, {
      ...order.toJson(),
      "status": "READY_FOR_DELIVERY",
      "timestamps.packedAt": FieldValue.serverTimestamp(),
    });

    batch.update(shopMaster, {
      "status": "READY_FOR_DELIVERY",
      "timestamps.packedAt": FieldValue.serverTimestamp(),
    });

    batch.update(userOrder, {
      "status": "READY_FOR_DELIVERY",
    });

    await batch.commit();
  }

  /// DELIVERY → ACCEPT
  Future<void> acceptOrder({
    required String cityPath,
    required OrderModel order,
    required DeliveryPartnerMini partner,
  }) async {
    final batch = _fs.batch();

    final readyRef =
    _publicRef(cityPath, order.shopId, "orders_ready_for_delivery", order.orderId);
    final transitRef =
    _publicRef(cityPath, order.shopId, "orders_in_transit", order.orderId);

    final shopMaster =
    _fs.collection("shops").doc(order.shopId).collection("orders").doc(order.orderId);

    final userOrder =
    _fs.collection("users").doc(order.customerId).collection("orders").doc(order.orderId);

    batch.delete(readyRef);

    batch.set(transitRef, {
      ...order.toJson(),
      "status": "IN_TRANSIT",
      "deliveryPartner": partner.toJson(),
      "timestamps.pickedAt": FieldValue.serverTimestamp(),
    });

    batch.update(shopMaster, {
      "status": "IN_TRANSIT",
      "deliveryPartner": partner.toJson(),
      "timestamps.pickedAt": FieldValue.serverTimestamp(),
    });

    batch.update(userOrder, {
      "status": "IN_TRANSIT",
    });

    await batch.commit();
  }

  /// DELIVERY → COMPLETE / FAIL
  Future<void> completeOrder({
    required String cityPath,
    required OrderModel order,
    required bool isFailed,
    String? failureReason,
  }) async {
    final batch = _fs.batch();

    final fromRef =
    _publicRef(cityPath, order.shopId, "orders_in_transit", order.orderId);

    final toCollection = isFailed ? "orders_failed" : "orders_delivered";
    final toRef =
    _publicRef(cityPath, order.shopId, toCollection, order.orderId);

    final shopMaster =
    _fs.collection("shops").doc(order.shopId).collection("orders").doc(order.orderId);

    final userOrder =
    _fs.collection("users").doc(order.customerId).collection("orders").doc(order.orderId);

    final partnerHistory = _fs
        .collection("delivery_partner_profiles")
        .doc(order.deliveryPartner!.partnerId)
        .collection("delivered_orders")
        .doc(order.orderId);

    batch.delete(fromRef);

    batch.set(toRef, {
      ...order.toJson(),
      "status": isFailed ? "FAILED" : "DELIVERED",
      "failureReason": failureReason,
      "timestamps.deliveredAt": FieldValue.serverTimestamp(),
    });

    batch.update(shopMaster, {
      "status": isFailed ? "FAILED" : "DELIVERED",
      "timestamps.deliveredAt": FieldValue.serverTimestamp(),
    });

    batch.update(userOrder, {
      "status": isFailed ? "FAILED" : "DELIVERED",
    });

    batch.set(partnerHistory, {
      ...order.toJson(),
      "finalStatus": isFailed ? "FAILED" : "DELIVERED",
      "completedAt": FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}