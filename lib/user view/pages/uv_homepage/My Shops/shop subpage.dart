import 'package:flutter/material.dart';
import 'package:getmystreet/shop%20view/model/shop%20model.dart';
import 'package:getmystreet/utilities/widgets/back_button_widget.dart';

import '../../../../shop view/model/product model.dart';
import '../../../cart_service.dart';
import '../../../shop_service.dart';
import '../../../user_location_service.dart';

class ShopSubPage extends StatefulWidget {
  ShopModel shop;
   ShopSubPage({required this.shop});

  @override
  State<ShopSubPage> createState() => _ShopSubPageState();
}

class _ShopSubPageState extends State<ShopSubPage> {
  List<ProductModel> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  loadProducts() async {
    final loc = await UserLocationService.getCurrentRegion();
    products = await ShopService.fetchRandomProducts(
        loc.firestorePath, widget.shop.shopId);
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            backButton(),
            Padding(
              padding: EdgeInsetsGeometry.symmetric(
                horizontal: 16,
                vertical: 5,
              ),
              child: Text(widget.shop.name),
            ),
            GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,        // 3 items per row
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,  // tuned for product image + text
              ),
              itemBuilder: (context, index) {
                final product = products[index];
                return _ProductGridCard(product: product);
              },
            )
          ],
        ),
      ),
    );
  }
}

class _ProductGridCard extends StatefulWidget {
  final ProductModel product;

  const _ProductGridCard({required this.product});

  @override
  State<_ProductGridCard> createState() => _ProductGridCardState();
}

class _ProductGridCardState extends State<_ProductGridCard> {
  bool _adding = false;

  Future<void> _addToCart() async {
    if (!widget.product.inStock) return;

    setState(() => _adding = true);

    try {
      await CartService.addToCart(widget.product);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.product.name} added to cart'),
            duration: const Duration(milliseconds: 900),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add item')),
        );
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Product Image
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: product.imageUrl != null
                  ? Image.network(
                product.imageUrl!,
                fit: BoxFit.cover,
                width: double.infinity,
              )
                  : Container(
                color: Colors.grey.shade200,
                alignment: Alignment.center,
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),

          const SizedBox(height: 6),

          /// Product Name
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 4),

          /// Price + Unit
          Text(
            '₹${product.price.toStringAsFixed(0)}'
                '${product.unit != null ? ' / ${product.unit}' : ''}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 2),

          /// Stock Status
          Text(
            product.inStock ? 'In Stock' : 'Out of Stock',
            style: TextStyle(
              fontSize: 11,
              color: product.inStock ? Colors.green : Colors.red,
            ),
          ),

          const SizedBox(height: 6),

          /// ➕ Add to Cart Button
          SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              onPressed: _adding || !product.inStock ? null : _addToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                product.inStock ? Colors.green : Colors.grey,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _adding
                  ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text(
                '+ Add',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}