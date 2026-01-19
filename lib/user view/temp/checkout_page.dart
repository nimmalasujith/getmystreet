import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/user%20view/temp/payment_service.dart';

import '../../models/address_model.dart';
import '../../shop view/model/shop address model.dart';
import '../../shop view/so orders/models/OrderModel.dart';
import '../cart_page.dart';
import '../cart_service.dart';


class CheckoutPage extends StatefulWidget {
  final String regionPath;
  final AddressModel deliveryAddress; // selected by user

  const CheckoutPage({Key? key, required this.regionPath, required this.deliveryAddress}) : super(key: key);

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool loading = false;
  List<CartItem> items = [];

  @override
  void initState() {
    super.initState();
    CartService.cartStream().first.then((list) => setState(() => items = list));
  }

  Future<void> placeAllOrders() async {
    setState(() => loading = true);
    // group by shop
    final Map<String, List<CartItem>> byShop = {};
    for (final it in items) {
      byShop.putIfAbsent(it.shopId, () => []);
      byShop[it.shopId]!.add(it);
    }

    // For each shop, calculate subtotal, delivery fee, then create order
    for (final entry in byShop.entries) {
      final shopId = entry.key;
      final shopItems = entry.value;
      final subtotal = shopItems.fold<double>(0, (p, c) => p + c.price * c.quantity);

      // fetch shop meta (delivery fee & free limit) from cart item (cached) or from shop doc
      final shopDeliveryFee = (shopItems.first.shopDeliveryFee ?? 0.0);
      final shopFreeLimit = (shopItems.first.shopFreeLimit ?? 500.0);
      final deliveryFee = subtotal >= shopFreeLimit ? 0.0 : shopDeliveryFee;

      final total = subtotal + deliveryFee;

      // Payment step (example)
      final paymentResult = await PaymentService.processPayment(amount: total, currency: "INR");
      if (!paymentResult.success) {
        // handle failed payment: show error & stop
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Payment failed: ${paymentResult.errorMessage}")));
        return;
      }

      // Build OrderModel
      final orderId = FirebaseFirestore.instance.collection("dummy").doc().id;
      final orderItems = shopItems.map((s) => OrderItem(
        productId: s.productId,
        name: s.name,
        quantity: s.quantity,
        price: s.price,
        image: s.image,
      )).toList();

      // Build shopAddress: you can fetch shop doc to fill ShopAddressModel or store minimal shop location in cart
      final shopDoc = await FirebaseFirestore.instance.doc("${widget.regionPath}/shops/$shopId").get();
      final shopAddress = ShopAddressModel.fromJson(shopDoc.data()!); // ensure shape matches

      final order = OrderModel(
        orderId: orderId,
        shopId: shopId,
        ownerId: shopDoc.data()!['ownerId'] ?? '',
        customerId: CartService.uid,
        deliveryPartnerId: null,
        status: "placed",
        paymentStatus: "paid",
        orderTime: DateTime.now(),
        expectedDelivery: DateTime.now().add(Duration(minutes: 45)),
        items: orderItems,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        totalAmount: total,
        deliveryAddress: widget.deliveryAddress,
        shopAddress: shopAddress,
      );

      // write order under shop path & delete cart items for that shop (atomic per-shop)
      final batch = FirebaseFirestore.instance.batch();
      final orderRef = FirebaseFirestore.instance.doc("${widget.regionPath}/shops/$shopId/orders/$orderId");
      batch.set(orderRef, order.toJson());

      // update shop counters
      final shopRef = FirebaseFirestore.instance.doc("${widget.regionPath}/shops/$shopId");
      batch.update(shopRef, {
        "ordersCount": FieldValue.increment(1),
        "activeOrdersCount": FieldValue.increment(1),
      });

      // delete cart docs for this shop
      for (final c in shopItems) {
        final cartDocId = "${c.shopId}_${c.productId}";
        final cartRef = FirebaseFirestore.instance.doc("users/${CartService.uid}/cart/$cartDocId");
        batch.delete(cartRef);
      }

      await batch.commit();
    }

    setState(() => loading = false);
    Navigator.pushReplacementNamed(context, "/order_success");
  }

  @override
  Widget build(BuildContext context) {
    // show grouped cart items + address + checkout button
    return Scaffold(
      appBar: AppBar(title: Text("Checkout")),
      body: loading ? Center(child: CircularProgressIndicator()) : Column(
        children: [
          // TODO: show address and cart grouping
          ElevatedButton(onPressed: placeAllOrders, child: Text("Pay & Place Orders"))
        ],
      ),
    );
  }
}