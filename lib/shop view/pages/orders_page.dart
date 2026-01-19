// lib/pages/orders_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrdersPage extends StatelessWidget {
  final String shopId;
  final String shopName;
  const OrdersPage({Key? key, required this.shopId, required this.shopName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Assumes orders are stored in: shops/{shopId}/orders or top-level 'orders' with shopId field
    final ordersStream = FirebaseFirestore.instance
        .collection('orders')
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: Text('Orders - $shopName')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ordersStream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text('No orders'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            separatorBuilder: (_, __) => const Divider(),
            itemCount: docs.length,
            itemBuilder: (ctx, i) {
              final data = docs[i].data();
              final id = docs[i].id;
              final status = data['status'] ?? 'new';
              final total = (data['total'] as num?)?.toDouble() ?? 0.0;
              final createdAt = data['createdAt'] != null ? DateTime.fromMillisecondsSinceEpoch((data['createdAt'] as int) * 1000) : null;

              return ListTile(
                title: Text('Order #$id'),
                subtitle: Text('Status: $status\nTotal: ₹${total.toStringAsFixed(2)}${createdAt != null ? '\n${createdAt.toLocal()}' : ''}'),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'accept') {
                      await docs[i].reference.update({'status': 'accepted'});
                    } else if (v == 'dispatch') {
                      await docs[i].reference.update({'status': 'dispatched'});
                    } else if (v == 'complete') {
                      await docs[i].reference.update({'status': 'completed'});
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'accept', child: Text('Accept')),
                    PopupMenuItem(value: 'dispatch', child: Text('Dispatch')),
                    PopupMenuItem(value: 'complete', child: Text('Complete')),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}