import 'package:cloud_firestore/cloud_firestore.dart';

import '../shop view/so orders/models/OrderModel.dart';
import 'models/delivery_person_model.dart';

class DeliveryOrderService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  /// ACCEPT ORDER
  Future<void> acceptOrder({
    required OrderModel order,
    required DocumentReference shopRef,
    required DeliveryPartnerMini partner,
  }) async {
    final ref = shopRef.collection("orders").doc(order.orderId);

    await _fs.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw Exception("Order not found");
      }

      if (snap["status"] != "READY_FOR_DELIVERY") {
        throw Exception("Order not ready");
      }

      tx.update(ref, {
        "status": "IN_TRANSIT",
        "timestamps.pickedAt": FieldValue.serverTimestamp(),
        "deliveryPartner": partner.toJson(),
      });
    });
  }

  /// COMPLETE ORDER
  Future<void> completeOrder({
    required OrderModel order,
    required DocumentReference shopRef,
    required String proofImageUrl,
    required String partnerId,
    required String ownerId,
  }) async {
    final now = FieldValue.serverTimestamp();

    final batch = _fs.batch();
    final orderRef = shopRef.collection("orders").doc(order.orderId);

    /// 1️⃣ Update original order
    batch.update(orderRef, {
      "status": "COMPLETED",
      "timestamps.deliveredAt": now,
      "proofImageUrl": proofImageUrl,
    });

    /// 2️⃣ Global completed orders
    batch.set(
      _fs.collection("completed_orders").doc(order.orderId),
      {
        ...order.toJson(),
        "completedAt": now,
      },
    );

    /// 3️⃣ Delivery partner history
    batch.set(
      _fs
          .collection("delivery_partner_profiles")
          .doc(partnerId)
          .collection("delivered_orders")
          .doc(order.orderId),
      {
        ...order.toJson(),
        "completedAt": now,
      },
    );

    /// 4️⃣ Owner history
    batch.set(
      _fs
          .collection("shop_owner_profiles")
          .doc(ownerId)
          .collection("delivered_orders")
          .doc(order.orderId),
      {
        ...order.toJson(),
        "completedAt": now,
      },
    );

    await batch.commit();
  }
}