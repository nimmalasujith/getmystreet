import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum OrderFilterType {
  city,
  area,
  pincode,
  radius,
}

class DeliveryPartnerHome extends StatefulWidget {
  final String partnerId;
  final LatLng currentLocation;

  const DeliveryPartnerHome({
    super.key,
    required this.partnerId,
    required this.currentLocation,
  });

  @override
  State<DeliveryPartnerHome> createState() => _DeliveryPartnerHomeState();
}

class _DeliveryPartnerHomeState extends State<DeliveryPartnerHome> {
  OrderFilterType _filterType = OrderFilterType.radius;
  String _filterValue = "Hyderabad";

  // ------------------------------------------------------------
  // FIRESTORE: FETCH READY ORDERS (NO collectionGroup)
  // ------------------------------------------------------------

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _ordersStream() {
    return FirebaseFirestore.instance
        .collection("regions")
        .doc("India")
        .collection("Telangana")
        .doc("Hyderabad")
        .collection("shops")
        .snapshots()
        .asyncMap((shopSnap) async {
      List<QueryDocumentSnapshot<Map<String, dynamic>>> allOrders = [];

      for (final shop in shopSnap.docs) {
        final ordersSnap = await shop.reference
            .collection("orders_ready_for_delivery")
            .get();

        allOrders.addAll(ordersSnap.docs);
      }

      return _applyFilter(allOrders);
    });
  }

  // ------------------------------------------------------------
  // FILTER LOGIC
  // ------------------------------------------------------------

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _applyFilter(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> orders,
      ) {
    return orders.where((doc) {
      final data = doc.data();
      final addr = data['shopAddress'] ?? {};

      switch (_filterType) {
        case OrderFilterType.city:
          return addr['city'] == _filterValue;

        case OrderFilterType.area:
          return addr['area'] == _filterValue;

        case OrderFilterType.pincode:
          return addr['pincode'] == _filterValue;

        case OrderFilterType.radius:
          final gp = addr['geoPoint'];
          if (gp is! GeoPoint) return false;

          final dist = _distanceKm(
            widget.currentLocation.latitude,
            widget.currentLocation.longitude,
            gp.latitude,
            gp.longitude,
          );
          return dist <= 5;
      }
    }).toList();
  }

  // ------------------------------------------------------------
  // DISTANCE UTILS
  // ------------------------------------------------------------

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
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

  // ------------------------------------------------------------
  // CORE MOVE FUNCTION (REUSABLE)
  // ------------------------------------------------------------

  Future<void> moveOrder({
    required DocumentReference fromRef,
    required CollectionReference toCollection,
    required Map<String, dynamic> extraUpdates,
  }) async {
    final fs = FirebaseFirestore.instance;

    await fs.runTransaction((tx) async {
      final snap = await tx.get(fromRef);

      if (!snap.exists || snap.data() == null) {
        throw Exception("Order not found");
      }

      final data = Map<String, dynamic>.from(snap.data() as Map);

      final newRef = toCollection.doc(fromRef.id);

      tx.set(newRef, {
        ...data,
        ...extraUpdates,
      });

      tx.delete(fromRef);
    });
  }

  // ------------------------------------------------------------
  // DELIVERY ACTIONS
  // ------------------------------------------------------------

  /// READY → IN_TRANSIT
  Future<void> acceptOrder({
    required DocumentReference readyOrderRef,
    required DocumentReference shopRef,
  }) async {
    await moveOrder(
      fromRef: readyOrderRef,
      toCollection: shopRef.collection("orders_in_transit"),
      extraUpdates: {
        "status": "IN_TRANSIT",
        "deliveryPartnerId": widget.partnerId,
        "pickedAt": FieldValue.serverTimestamp(),
      },
    );
  }

  /// IN_TRANSIT → DELIVERED
  Future<void> markDelivered({
    required DocumentReference inTransitRef,
    required DocumentReference shopRef,
  }) async {
    await moveOrder(
      fromRef: inTransitRef,
      toCollection: shopRef.collection("orders_delivered"),
      extraUpdates: {
        "status": "DELIVERED",
        "deliveredAt": FieldValue.serverTimestamp(),
      },
    );
  }

  // ------------------------------------------------------------
  // UI
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nearby Orders")),
      body: Column(
        children: [
          _filterBar(),
          Expanded(
            child: StreamBuilder<
                List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
              stream: _ordersStream(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final orders = snap.data!;
                if (orders.isEmpty) {
                  return const Center(child: Text("No nearby orders"));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (_, i) {
                    final doc = orders[i];
                    final data = doc.data();
                    final shopRef = doc.reference.parent.parent!;

                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        title: Text("Order ${data['orderId']}"),
                        subtitle: Text(
                          "₹${data['totalAmount']} • ${data['shopAddress']?['area']}",
                        ),
                        trailing: ElevatedButton(
                          onPressed: () => acceptOrder(
                            readyOrderRef: doc.reference,
                            shopRef: shopRef,
                          ),
                          child: const Text("Accept"),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // FILTER BAR
  // ------------------------------------------------------------

  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<OrderFilterType>(
              value: _filterType,
              items: const [
                DropdownMenuItem(
                    value: OrderFilterType.radius,
                    child: Text("Within 5 KM")),
                DropdownMenuItem(
                    value: OrderFilterType.city, child: Text("City")),
                DropdownMenuItem(
                    value: OrderFilterType.area, child: Text("Area")),
                DropdownMenuItem(
                    value: OrderFilterType.pincode, child: Text("Pincode")),
              ],
              onChanged: (v) => setState(() => _filterType = v!),
            ),
          ),
          const SizedBox(width: 10),
          if (_filterType != OrderFilterType.radius)
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: "Enter value",
                  border: OutlineInputBorder(),
                ),

                onChanged: (v) => _filterValue = v,
              ),
            ),
        ],
      ),
    );
  }
}