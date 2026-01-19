import 'package:flutter/material.dart';
import 'package:getmystreet/user%20view/shop_service.dart';
import '../shop view/model/product model.dart';
import 'product_tile.dart';

class RandomProductsRow extends StatefulWidget {
  final String shopId;
  final String shopPath;

  const RandomProductsRow({
    required this.shopId,
    required this.shopPath,
    super.key,
  });

  @override
  State<RandomProductsRow> createState() => _RandomProductsRowState();
}

class _RandomProductsRowState extends State<RandomProductsRow> {
  List<ProductModel> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  loadProducts() async {
    products = await ShopService.fetchRandomProducts(
        widget.shopPath, widget.shopId);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return Container();

    return SizedBox(
      height: 200,
      child: ListView.separated(
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        itemBuilder: (_, i) => ProductTile(product: products[i]),
      ),
    );
  }
}