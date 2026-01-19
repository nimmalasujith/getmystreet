// lib/pages/owner_home_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/shop%20view/pages/orders_page.dart';
import 'package:getmystreet/shop%20view/pages/so%20settings%20page/settings_page.dart';
import 'package:getmystreet/shop%20view/services/firestore_service.dart';
import 'package:getmystreet/shop%20view/shop%20CRUD/add_product_page.dart';
import 'package:getmystreet/shop%20view/shop%20CRUD/create_shop_page.dart';
import 'package:getmystreet/shop%20view/widgets/shop_selector_bottom_sheet.dart';

import '../../model/product model.dart';
import '../../model/shop model.dart';

// lib/pages/shop_owner_home_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../orders.dart';

class ShopOwnerHomePage extends StatefulWidget {
  const ShopOwnerHomePage({Key? key}) : super(key: key);

  @override
  State<ShopOwnerHomePage> createState() => _ShopOwnerHomePageState();
}

class _ShopOwnerHomePageState extends State<ShopOwnerHomePage> {
  final FirestoreService _fs = FirestoreService();
  ShopModel? _selectedShop;
  bool _loadingShops = true;
  List<ShopModel> _myShops = [];

  @override
  void initState() {
    super.initState();
    _loadOwnerShops();
  }

  Future<void> _loadOwnerShops() async {
    setState(() => _loadingShops = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() {
        _myShops = [];
        _loadingShops = false;
      });
      return;
    }

    try {
      final shops = await _fs.listShopsByOwner(uid);
      setState(() {
        _myShops = shops;
        if (_myShops.isNotEmpty && _selectedShop == null) {
          _selectedShop = _myShops.first;
        }
      });
    } catch (e) {
      debugPrint('Load shops error: $e');
    } finally {
      setState(() => _loadingShops = false);
    }
  }

  void _openShopSelector() async {
    final picked = await showModalBottomSheet<ShopModel>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Select shop'),
              trailing: IconButton(
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final created = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateShopPage()),
                  );
                  if (created == true) await _loadOwnerShops();
                },
              ),
            ),
            SizedBox(
              height: 320,
              child: ListView.builder(
                itemCount: _myShops.length,
                itemBuilder: (ctx, i) {
                  final s = _myShops[i];
                  return ListTile(
                    title: Text(s.name),
                    subtitle: Text(s.address.fullAddress),
                    onTap: () => Navigator.pop(ctx, s),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (picked != null) setState(() => _selectedShop = picked);
  }

  void _onAddProduct() {
    if (_selectedShop == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a shop first')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddProductPage(
          shopId: _selectedShop!.shopId,
          shopName: _selectedShop!.name,
          locationAddress: _selectedShop!.address,
        ),
      ),
    );
  }

  void _openOrders() {
    if (_selectedShop == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a shop first')),
      );
      return;
    }
    // Navigate to orders page (implement OrdersPage in your app)
    // Navigator.push(context, MaterialPageRoute(builder: (_) => OrdersPage(shopId: _selectedShop!.shopId)));
  }

  int selectedIndex = 0;

  final List<SideMenuItem> menuItems = [
    SideMenuItem(
      label: "All",
      imageUrl:
          "https://cdn.zeptonow.com/production/tr:w-90,ar-120-120,pr-true,f-auto,q-40/cms/sub_category/102e9688-c220-4a0e-bc35-0f0b16de6ad1.png",
    ),
    SideMenuItem(
      label: "Fruit",
      imageUrl: "https://cdn-icons-png.flaticon.com/512/415/415733.png",
    ),
    SideMenuItem(
      label: "Home",
      imageUrl: "https://cdn-icons-png.flaticon.com/512/1946/1946433.png",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final title = _selectedShop == null ? 'Select Shop' : _selectedShop!.name;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: _loadingShops
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.blueGrey.shade100,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 3,
                            ),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: _openShopSelector,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blueGrey.shade900,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          title,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.arrow_drop_down,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (_selectedShop != null)
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => CreateShopPage(
                                            editShop: _selectedShop,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(25),
                                        color: Colors.white,
                                        border: Border.all(
                                          color: Colors.blueGrey.shade100,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(5),
                                      margin: EdgeInsets.only(left: 10),
                                      child: Icon(Icons.edit),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Spacer(),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.blueGrey.shade100,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(Icons.search, size: 18),
                                Text(" search", style: TextStyle(height: 0)),
                              ],
                            ),
                          ),
                          if (_selectedShop != null)
                            InkWell(
                              onTap: () {},
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.blueGrey.shade100,
                                  ),
                                ),
                                padding: EdgeInsets.all(5),
                                margin: EdgeInsets.only(left: 10),
                                child: Icon(Icons.menu),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // ElevatedButton(
                    //   onPressed: () {
                    //     final regionPath =
                    //         _selectedShop!.address.firestoreShopCollectionPath.split('/shops').first;
                    //
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (context) => OwnerOrdersPage(
                    //           regionPath: regionPath,
                    //           shopId: _selectedShop!.shopId,
                    //         ),
                    //       ),
                    //     );
                    //   },
                    //   child: Text("Orders"),
                    // ),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: menuItems.length,
                              itemBuilder: (context, index) {
                                final item = menuItems[index];
                                final isSelected = selectedIndex == index;

                                return InkWell(
                                  onTap: () =>
                                      setState(() => selectedIndex = index),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.transparent,
                                      border: Border(
                                        left: BorderSide(
                                          color: isSelected
                                              ? Colors.blue
                                              : Colors.transparent,
                                          width: 4,
                                        ),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                          height: 45,
                                          child: Image.network(item.imageUrl),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item.label,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: _selectedShop == null
                                ? const Center(child: Text('No shop selected'))
                                : StreamBuilder<
                                    QuerySnapshot<Map<String, dynamic>>
                                  >(
                                    stream: FirebaseFirestore.instance
                                        .collection('shops')
                                        .doc(_selectedShop!.shopId)
                                        .collection('products')
                                        .orderBy('createdAt', descending: true)
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState ==
                                          ConnectionState.waiting)
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      final docs = snapshot.data?.docs ?? [];
                                      if (docs.isEmpty)
                                        return const Center(
                                          child: Text('No products yet'),
                                        );
                                      return TabBarView(
                                        children: [
                                          GridView.builder(
                                            gridDelegate:
                                                const SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: 2,
                                                  childAspectRatio: 0.65,
                                                  crossAxisSpacing: 12,
                                                  mainAxisSpacing: 12,
                                                ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                            itemCount: docs.length,
                                            shrinkWrap: true,

                                            itemBuilder: (ctx, i) {
                                              final d = docs[i].data();
                                              final product =
                                                  ProductModel.fromJson({
                                                    ...d,
                                                    'id': docs[i].id,
                                                  });
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  AspectRatio(
                                                    aspectRatio: 1,
                                                    child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                      child:
                                                          product.imageUrl !=
                                                                  null &&
                                                              product
                                                                  .imageUrl!
                                                                  .isNotEmpty
                                                          ? Image.network(
                                                              product.imageUrl!,
                                                              width: double
                                                                  .infinity,
                                                              fit: BoxFit.cover,
                                                            )
                                                          : Container(
                                                              color: Colors
                                                                  .grey
                                                                  .shade200,
                                                              child: const Icon(
                                                                Icons
                                                                    .inventory_2,
                                                                size: 50,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                            ),
                                                    ),
                                                  ),

                                                  SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          product.name,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                height: 0,
                                                              ),
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                      PopupMenuButton<String>(
                                                        onSelected: (value) async {
                                                          if (value == "edit") {
                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (context) => AddProductPage(
                                                                  shopId: product
                                                                      .shopId,
                                                                  shopName: product
                                                                      .shopName!,
                                                                  existingProduct:
                                                                      product,
                                                                ),
                                                              ),
                                                            );
                                                          } else if (value ==
                                                              "delete") {
                                                            await FirebaseFirestore
                                                                .instance
                                                                .collection(
                                                                  'shops',
                                                                )
                                                                .doc(
                                                                  _selectedShop!
                                                                      .shopId,
                                                                )
                                                                .collection(
                                                                  'products',
                                                                )
                                                                .doc(product.id)
                                                                .delete();

                                                            ScaffoldMessenger.of(
                                                              context,
                                                            ).showSnackBar(
                                                              const SnackBar(
                                                                content: Text(
                                                                  'Product deleted',
                                                                ),
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        itemBuilder: (context) => [
                                                          const PopupMenuItem(
                                                            value: 'edit',
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.edit,
                                                                  size: 18,
                                                                ),
                                                                SizedBox(
                                                                  width: 10,
                                                                ),
                                                                Text("Edit"),
                                                              ],
                                                            ),
                                                          ),
                                                          const PopupMenuItem(
                                                            value: 'delete',
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.delete,
                                                                  size: 18,
                                                                  color: Colors
                                                                      .red,
                                                                ),
                                                                SizedBox(
                                                                  width: 10,
                                                                ),
                                                                Text("Delete"),
                                                              ],
                                                            ),
                                                          ),
                                                        ],

                                                        child: const Icon(
                                                          Icons.more_vert,
                                                          size: 20,
                                                        ),
                                                        padding:
                                                            EdgeInsets.zero,
                                                        constraints:
                                                            const BoxConstraints(
                                                              // removes default min size
                                                              minWidth: 0,
                                                              minHeight: 0,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        '₹${product.price.toStringAsFixed(2)}',
                                                        style:  TextStyle(
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.green.shade900,
                                                        ),
                                                      ),
                                                      SizedBox(width: 10),
                                                      Text(
                                                        product.unit ?? "",
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors
                                                              .grey
                                                              .shade600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        floatingActionButton: _selectedShop != null
            ? Padding(
                padding: const EdgeInsets.only(bottom: 50.0),
                child: FloatingActionButton.extended(
                  backgroundColor: Colors.blueGrey.shade900,
                  foregroundColor: Colors.white,
                  onPressed: _onAddProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Product'),
                ),
              )
            : null,
      ),
    );
  }
}

class SideMenuItem {
  final String label;
  final String imageUrl;

  SideMenuItem({required this.label, required this.imageUrl});
}
