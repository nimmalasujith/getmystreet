import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../shop view/model/product model.dart';
import '../cart_service.dart';


class ProductSearchPage extends StatefulWidget {
  final String regionPath;
  const ProductSearchPage({Key? key, required this.regionPath}) : super(key: key);

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final TextEditingController _q = TextEditingController();
  List<ProductModel> results = [];
  bool loading = false;

  Future<void> doSearch(String q) async {
    if (q.trim().isEmpty) {
      setState(() => results = []);
      return;
    }
    setState(() => loading = true);
    // naive approach: collectionGroup search across products in region (per-shop). Firestore doesn't let you restrict collectionGroup to region path easily.
    // Simpler: query each shop's products — if you have many shops, prefer external search.
    final shopColl = FirebaseFirestore.instance.collection("${widget.regionPath}/shops");
    final shopSnap = await shopColl.get();
    final List<ProductModel> found = [];
    for (final s in shopSnap.docs) {
      final shopId = s.id;
      final pSnap = await FirebaseFirestore.instance
          .collection("${widget.regionPath}/shops/$shopId/products")
          .where('name_lowercase', isEqualTo: q.toLowerCase())
          .limit(20)
          .get();
      for (final d in pSnap.docs) {
        final p = ProductModel.fromJson(d.data());

        // Since product comes from /shopId/products, we update the shopId manually
        final updated = p.copyWith(
          id: d.id,
          shopId: shopId,
        );

        found.add(updated);
      }
    }
    setState(() {
      results = found;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _q,
          textInputAction: TextInputAction.search,
          onSubmitted: doSearch,
          decoration: InputDecoration(hintText: "Search products..."),
        ),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: results.length,
        itemBuilder: (ctx, i) {
          final p = results[i];
          return ListTile(
            title: Text(p.name),
            subtitle: Text("${p.shopName ?? p.shopId} • ₹${p.price}"),
            trailing: ElevatedButton(onPressed: () => CartService.addToCart(p), child: Text("+ Add")),
          );
        },
      ),
    );
  }
}