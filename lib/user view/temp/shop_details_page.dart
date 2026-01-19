import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../shop view/model/product model.dart';
import '../../shop view/model/shop model.dart';
import '../cart_service.dart';


class ShopDetailsPage extends StatefulWidget {
  final ShopModel shop;
  final String regionPath; // "India/Telangana/Rangareddy/Hyderabad"

  const ShopDetailsPage({Key? key, required this.shop, required this.regionPath}) : super(key: key);

  @override
  State<ShopDetailsPage> createState() => _ShopDetailsPageState();
}

class _ShopDetailsPageState extends State<ShopDetailsPage> {
  late final CollectionReference productsRef;

  @override
  void initState() {
    super.initState();
    productsRef = FirebaseFirestore.instance.collection("${widget.regionPath}/shops/${widget.shop.shopId}/products");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.shop.name),
        actions: [
          IconButton(icon: Icon(Icons.shopping_cart), onPressed: () => Navigator.pushNamed(context, '/cart')),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: productsRef.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final p = ProductModel.fromJson(data); // implement ProductModel.fromJson
              return ListTile(
                leading: Image.network(p.imageUrl!, width: 56, height: 56, fit: BoxFit.cover),
                title: Text(p.name),
                subtitle: Text("₹${p.price.toStringAsFixed(2)}"),
                trailing: ElevatedButton(
                  child: Text("+ Add"),
                  onPressed: () async {
                    await CartService.addToCartFromShop(
                      uid: CartService.uid,
                      regionPath: widget.regionPath,
                      shopId: widget.shop.shopId,
                      product: p,
                      shopModel: widget.shop,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Added to cart")));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}