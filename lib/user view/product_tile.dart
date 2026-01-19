import 'package:flutter/material.dart';
import '../shop view/model/product model.dart';
import 'cart_service.dart';

class ProductTile extends StatelessWidget {
  final ProductModel product;

  const ProductTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Image.network(product.imageUrl!, height: 70, width: 70),
          Text(product.name, maxLines: 1),
          Text("₹${product.price}"),
          const SizedBox(height: 5),
          ElevatedButton(
            onPressed: () {
              CartService.addToCart(product);
            },
            child: const Text("+ Add"),
          )
        ],
      ),
    );
  }
}