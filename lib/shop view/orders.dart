import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/shop%20view/so%20orders/models/OrderModel.dart';


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OwnerOrdersPage extends StatefulWidget {
  final DocumentReference shopRef;
  final String ownerId;

  const OwnerOrdersPage({
    super.key,
    required this.shopRef,
    required this.ownerId,
  });

  @override
  State<OwnerOrdersPage> createState() => _OwnerOrdersPageState();
}

class _OwnerOrdersPageState extends State<OwnerOrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // TAB ORDER IS IMPORTANT
  final List<_OrderTab> _tabs = const [
    _OrderTab("PLACED", "New", "orders_placed"),
    _OrderTab("READY", "Ready", "orders_ready_for_delivery"),
    _OrderTab("TRANSIT", "In Transit", "orders_in_transit"),
    _OrderTab("DONE", "Completed", "orders_delivered"),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ---------------- STREAM ----------------

  Stream<List<OrderModel>> _ordersStream(String collection) {
    print(collection);
    print(">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");
    return widget.shopRef
        .collection(collection)
        .orderBy("timestamps.placedAt", descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => OrderModel.fromJson(d.data())).toList(),
    );
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders"),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((e) => Tab(text: e.label)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map(_tabView).toList(),
      ),
    );
  }

  Widget _tabView(_OrderTab tab) {
    return StreamBuilder<List<OrderModel>>(
      stream: _ordersStream(tab.collection),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(child: Text(snap.error.toString()));
        }

        final orders = snap.data ?? [];
        if (orders.isEmpty) {
          return Center(child: Text("No ${tab.label} orders"));
        }

        return ListView.builder(
          itemCount: orders.length,
          itemBuilder: (_, i) {
            final o = orders[i];

            return Card(
              margin: const EdgeInsets.all(12),
              child: ListTile(
                title: Text("Order #${o.orderId}"),
                subtitle: Text(
                  "₹${o.totalAmount} • ${o.deliveryAddress.shortAddress ?? ""}",
                ),
                trailing: _statusChip(tab.label),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OwnerOrderDetailsPage(
                        order: o,
                        shopRef: widget.shopRef,
                        isPlacedTab: tab.collection == "orders_placed",
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _statusChip(String label) {
    final color = {
      "New": Colors.orange,
      "Ready": Colors.blue,
      "In Transit": Colors.purple,
      "Completed": Colors.green,
    }[label]!;

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
    );
  }
}

// ---------------- TAB MODEL ----------------
class OwnerOrderDetailsPage extends StatelessWidget {
  final OrderModel order;
  final DocumentReference shopRef;
  final bool isPlacedTab;

  const OwnerOrderDetailsPage({
    super.key,
    required this.order,
    required this.shopRef,
    required this.isPlacedTab,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Details")),
      bottomNavigationBar: isPlacedTab
          ? SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
            onPressed: () async {
              await OwnerOrderMoveService().markReady(
                shopRef: shopRef,
                order: order,
              );

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Mark Ready for Delivery"),
          ),
        ),
      )
          : null,
      body: _body(),
    );
  }

  Widget _body() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section("Order Info"),
          _row("Order ID", order.orderId),
          _row("Payment", order.paymentStatus),
          _row("Placed At", _fmt(order.placedAt)),
          const Divider(height: 32),
          _section("Items"),
          ...order.items.map(_item),
          const Divider(height: 32),
          _section("Bill"),
          _price("Subtotal", order.subtotal),
          _price("Delivery Fee", order.deliveryFee),
          _price("Total", order.totalAmount, bold: true),
        ],
      ),
    );
  }

  Widget _section(String t) =>
      Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(width: 120, child: Text(l, style: const TextStyle(color: Colors.grey))),
      Expanded(child: Text(v)),
    ]),
  );

  Widget _price(String l, double v, {bool bold = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l),
      Text("₹${v.toStringAsFixed(2)}",
          style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
    ],
  );

  Widget _item(OrderItem i) =>
      Text("${i.name}  × ${i.quantity}  (₹${i.price})");

  String _fmt(Timestamp t) {
    final d = t.toDate();
    return "${d.day}/${d.month}/${d.year}  ${d.hour}:${d.minute.toString().padLeft(2, '0')}";
  }
}
class _OrderTab {
  final String code;
  final String label;
  final String collection;

  const _OrderTab(this.code, this.label, this.collection);
}


class OrderDetailsPage extends StatelessWidget {
  final OrderModel order;
  final DocumentReference shopRef;

  const OrderDetailsPage({
    super.key,
    required this.order,
    required this.shopRef,
  });

  @override
  Widget build(BuildContext context) {
    final bool canMarkReady = order.status == "PLACED";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
      ),
      bottomNavigationBar: canMarkReady
          ? SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              try {
                await OrderService().markReadyForDelivery(
                  order: order,
                  shopRef: shopRef,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            },
            child: const Text("Mark Ready for Delivery"),
          ),
        ),
      )
          : null,
      body: _body(),
    );
  }

  Widget _body() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section("Order Info"),
          _row("Order ID", order.orderId),
          _row("Status", order.status),
          _row("Payment", order.paymentStatus),
          _row("Placed At", _fmt(order.placedAt)),

          if (order.packedAt != null)
            _row("Packed At", _fmt(order.packedAt!)),
          if (order.pickedAt != null)
            _row("Picked At", _fmt(order.pickedAt!)),
          if (order.deliveredAt != null)
            _row("Delivered At", _fmt(order.deliveredAt!)),

          const Divider(height: 32),

          _section("Customer"),
          _row(
            "Address",
            order.deliveryAddress.shortAddress ??
                "",
          ),
          if (order.deliveryAddress.recipientName != null)
            _row("Recipient", order.deliveryAddress.recipientName!),
          if (order.deliveryAddress.recipientPhone != null)
            _row("Phone", order.deliveryAddress.recipientPhone!),

          const Divider(height: 32),

          _section("Items"),
          ...order.items.map((i) => _item(i)),

          const Divider(height: 32),

          _section("Bill"),
          _price("Subtotal", order.subtotal),
          _price("Delivery Fee", order.deliveryFee),
          const Divider(),
          _price("Total", order.totalAmount, bold: true),
        ],
      ),
    );
  }

  // ---------------- UI HELPERS ----------------

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(t,
        style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold)),
  );

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(l,
              style: const TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.w500)),
        ),
        Expanded(child: Text(v)),
      ],
    ),
  );

  Widget _price(String l, double v, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(l),
        Text(
          "₹${v.toStringAsFixed(2)}",
          style: TextStyle(fontWeight: bold ? FontWeight.bold : null),
        ),
      ],
    ),
  );

  Widget _item(OrderItem i) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(i.name)),
        Text("${i.quantity} × ₹${i.price}"),
      ],
    ),
  );

  String _fmt(Timestamp t) {
    final d = t.toDate();
    return "${d.day}/${d.month}/${d.year}  ${d.hour}:${d.minute.toString().padLeft(2, '0')}";
  }
}

class OrderService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  /// OWNER ACTION: MARK ORDER AS READY
  Future<void> markReadyForDelivery({
    required OrderModel order,
    required DocumentReference shopRef,
  }) async {
    final orderRef = shopRef.collection("orders").doc(order.orderId);

    await _fs.runTransaction((tx) async {
      final snap = await tx.get(orderRef);

      if (!snap.exists) {
        throw Exception("Order not found");
      }

      final currentStatus = snap.get("status");
      if (currentStatus != "PLACED") {
        throw Exception("Order is not in PLACED state");
      }

      tx.update(orderRef, {
        "status": "READY_FOR_DELIVERY",
        "timestamps.packedAt": FieldValue.serverTimestamp(),
      });
    });
  }

  /// DELIVERY ACTION: COMPLETE ORDER
  Future<void> completeOrder({
    required OrderModel order,
    required String ownerId,
    required DocumentReference shopRef,
  }) async {
    final orderRef = shopRef.collection("orders").doc(order.orderId);
    final completedRef =
    _fs.collection("completed_orders").doc(order.orderId);
    final ownerDeliveredRef = _fs
        .collection("shop_owner_profiles")
        .doc(ownerId)
        .collection("delivered_orders")
        .doc(order.orderId);

    await _fs.runTransaction((tx) async {
      final snap = await tx.get(orderRef);

      if (!snap.exists) {
        throw Exception("Order not found");
      }

      final currentStatus = snap.get("status");
      if (currentStatus != "IN_TRANSIT") {
        throw Exception("Order is not in transit");
      }

      final now = FieldValue.serverTimestamp();
      final data = snap.data()!;

      tx.update(orderRef, {
        "status": "COMPLETED",
        "timestamps.deliveredAt": now,
      });

      tx.set(completedRef, {
        ...data,
        "status": "COMPLETED",
        "completedAt": now,
      });

      tx.set(ownerDeliveredRef, {
        ...data,
        "status": "COMPLETED",
        "completedAt": now,
      });
    });
  }
}
class OwnerOrderMoveService {
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  /// MOVE: PLACED → READY
  Future<void> markReady({
    required DocumentReference shopRef,
    required OrderModel order,
  }) async {
    final placedRef =
    shopRef.collection("orders_placed").doc(order.orderId);

    final readyRef =
    shopRef.collection("orders_ready_for_delivery").doc(order.orderId);

    final snap = await placedRef.get();
    if (!snap.exists) throw Exception("Order not found");

    final data = snap.data()!;

    final batch = _fs.batch();

    batch.set(readyRef, {
      ...data,
      "timestamps": {
        ...data["timestamps"],
        "packedAt": FieldValue.serverTimestamp(),
      },
    });

    batch.delete(placedRef);

    await batch.commit();
  }
}