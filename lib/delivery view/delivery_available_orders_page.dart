import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../shop view/so orders/models/OrderModel.dart';
import 'delivery_order_service.dart';
import 'models/delivery_person_model.dart';

import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DeliveryAvailableOrdersPage extends StatelessWidget {
  final LatLng currentLocation;
  final String cityPath;

  const DeliveryAvailableOrdersPage({
    super.key,
    required this.currentLocation,
    required this.cityPath,
  });

  Stream<QuerySnapshot<Map<String, dynamic>>> _stream() {
    return FirebaseFirestore.instance
        .collectionGroup("orders_ready_for_delivery")
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nearby Orders")),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snap.data!.docs.where((d) {
            final o = OrderModel.fromJson(d.data());
            final gp = o.shopAddress.geoPoint;
            if (gp == null) return false;

            final dist = _distance(
              currentLocation.latitude,
              currentLocation.longitude,
              gp.latitude,
              gp.longitude,
            );
            return dist <= 5;
          }).toList();

          if (docs.isEmpty) {
            return const Center(child: Text("No nearby orders"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final order = OrderModel.fromJson(docs[i].data());
              return ListTile(
                title: Text("Order ${order.orderId}"),
                subtitle: Text(order.deliveryAddress.city),
              );
            },
          );
        },
      ),
    );
  }

  double _distance(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371;
    final dLat = _deg(lat2 - lat1);
    final dLon = _deg(lon2 - lon1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
            cos(_deg(lat1)) *
                cos(_deg(lat2)) *
                sin(dLon / 2) *
                sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _deg(double d) => d * pi / 180;
}