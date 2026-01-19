import 'package:flutter/material.dart';

import '../shop view/model/shop model.dart';

class ShopCard extends StatelessWidget {
  final ShopModel shop;

  const ShopCard({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    // Safe image fallback
    final String imageUrl =
    (shop.images != null && shop.images!.isNotEmpty)
        ? shop.images!.first
        : "https://via.placeholder.com/150"; // fallback image

    // Safe address fallback
    final String address = shop.address?.fullAddress ?? "No address available";

    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          height: 50,
          width: 50,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(shop.name),
      subtitle: Text(address),
      onTap: () {
        Navigator.pushNamed(context, "/shop", arguments: shop);
      },
    );
  }
}