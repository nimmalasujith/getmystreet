import 'package:flutter/material.dart';
import 'package:getmystreet/user%20view/pages/uv_homepage/My%20Shops/shop%20subpage.dart';

import '../../../category model.dart';
import '../../../shop view/model/shop model.dart';

class CategoryShopSection extends StatefulWidget {
  final List<CategoryModel> categories;
  final List<ShopModel> allShops;

  const CategoryShopSection({
    super.key,
    required this.categories,
    required this.allShops,
  });

  @override
  State<CategoryShopSection> createState() => _CategoryShopSectionState();
}

class _CategoryShopSectionState extends State<CategoryShopSection> {
  late List<CategoryModel> _tabs;
  String _selectedCategoryId = 'ALL';

  @override
  void initState() {
    super.initState();

    _tabs = [
      CategoryModel(categoryId: 'ALL', name: 'All', image: ''),
      ...widget.categories,
    ];
  }

  List<ShopModel> get filteredShops {
    if (_selectedCategoryId == 'ALL') {
      return widget.allShops;
    }
    return widget.allShops
        .where((s) => s.categoryId == _selectedCategoryId)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 30),
        _categoryTabs(),
        const SizedBox(height: 6),
        _shopHorizontalGrid(),
      ],
    );
  }

  Widget _categoryTabs() {
    return SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (_, i) {
          final c = _tabs[i];
          final selected = _selectedCategoryId == c.categoryId;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryId = c.categoryId;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Colors.black : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                c.name,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemCount: _tabs.length,
      ),
    );
  }

  Widget _shopHorizontalGrid() {
    final shops = filteredShops;

    if (shops.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text('No shops found')),
      );
    }

    return SizedBox(
      height: 300,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // up & down
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: shops.length,
        itemBuilder: (_, i) {
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ShopSubPage(shop: shops[i],)),
              );
            },
            child: _shopCard(shops[i]),
          );
        },
      ),
    );
  }

  Widget _shopCard(ShopModel shop) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: shop.images.isNotEmpty
                  ? Image.network(
                      shop.images.first,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    )
                  : Container(color: Colors.grey.shade300),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            shop.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            shop.address.area,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
