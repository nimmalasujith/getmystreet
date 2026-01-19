import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryPartnerHome extends StatelessWidget {
  final String partnerId;
  final List<String> servingPincodes; // loaded from partner doc

  const DeliveryPartnerHome({Key? key, required this.partnerId, required this.servingPincodes}) : super(key: key);

  Stream<QuerySnapshot> readyOrdersStream() {
    // use collectionGroup to get all ready_to_delivery across DB
    // Note: you can filter by shopAddress.pincode if you stored it inside the order.
    return FirebaseFirestore.instance
        .collectionGroup('orders')
        .where('shopAddress.pincode', whereIn: servingPincodes)
        .where('status', isEqualTo: 'ready')
        .snapshots();
  }

  Future<void> acceptOrder(String docPath, String orderId) async {
    // docPath is full path to doc returned by collectionGroup: e.g. India/Telangana/.../shops/{shopId}/ready_to_delivery/{orderId}
    final ref = FirebaseFirestore.instance.doc(docPath);
    await ref.update({
      'deliveryPartnerId': partnerId,
      'status': 'picked',
      'pickedAt': FieldValue.serverTimestamp()
    });

    // Optionally copy to /<...>/shops/{shopId}/orders/{orderId} or leave as-is.
  }

  Future<void> markDelivered(String docPath) async {
    final ref = FirebaseFirestore.instance.doc(docPath);
    final data = (await ref.get()).data() as Map<String,dynamic>;
    final batch = FirebaseFirestore.instance.batch();

    // compute delivered path by replacing 'ready_to_delivery' with 'delivered'
    final deliveredPath = docPath.replaceFirst('/ready_to_delivery/', '/delivered/');
    final deliveredRef = FirebaseFirestore.instance.doc(deliveredPath);

    batch.set(deliveredRef, {
      ...data,
      'status': 'delivered',
      'deliveredAt': FieldValue.serverTimestamp(),
    });
    batch.delete(ref);

    // decrement activeOrdersCount on shop
    // extract shop path:
    final shopPrefix = docPath.split('/orders/')[0];
    final shopRef = FirebaseFirestore.instance.doc(shopPrefix);
    batch.update(shopRef, {
      'activeOrdersCount': FieldValue.increment(-1),
      'deliveredOrdersCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: readyOrdersStream(),
      builder: (ctx, snap) {
        if (!snap.hasData) return Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;
        if (docs.isEmpty) return Center(child: Text("No nearby orders"));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (c, i) {
            final doc = docs[i];
            final data = doc.data() as Map<String,dynamic>;
            final orderId = data['orderId'] ?? doc.id;
            final shopName = data['shopAddress']?['area'] ?? 'Shop';
            return ListTile(
              title: Text("Order $orderId"),
              subtitle: Text("${data['totalAmount']} • ${shopName}"),
              trailing: Column(
                children: [
                  ElevatedButton(onPressed: () => acceptOrder(doc.reference.path, orderId), child: Text("Accept")),
                  SizedBox(height:4),
                  ElevatedButton(onPressed: () => markDelivered(doc.reference.path), child: Text("Delivered")),
                ],
              ),
            );
          },
        );
      },
    );
  }
}