import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:getmystreet/category%20model.dart';
import 'package:getmystreet/user%20view/pages/uv_homepage/t1.dart';
import 'package:getmystreet/user%20view/random_products_row.dart';
import 'package:getmystreet/user%20view/shop_card.dart';
import 'package:getmystreet/user%20view/shop_service.dart';
import 'package:getmystreet/user%20view/user_location_service.dart';

import '../../../address/address_home_widget.dart';
import '../../../shop view/model/shop model.dart';
import '../settingspage/settingsPage.dart';
import 'My_Services_Page/my_services_page.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({super.key});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int selectedMainTab = 0;
  bool loading = true;
  String? regionPath;
  List<ShopModel> shops = [];

  @override
  void initState() {
    super.initState();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    final loc = await UserLocationService.getCurrentRegion();
    // returns "India/Telangana/Rangareddy/Hyderabad"
    print(loc.firestorePath);


    regionPath = loc.firestorePath;

    shops = await ShopService.fetchShops(regionPath!);

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            /// ✅ LEFT SIDE gets bounded width
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    '~One Day Delivery ⚡',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  SizedBox(height: 2),
                                  HomeAddressBar(),
                                ],
                              ),
                            ),
                            SizedBox(width: 20,),

                            /// ✅ RIGHT SIDE fixed size
                            InkWell(
                              onTap: (){
                                Navigator.push(context, MaterialPageRoute(builder: (context)=>UVSettingsPage()));
                              },
                              child: CircleAvatar(
                                backgroundColor: Colors.blueGrey,
                                child: Icon(Icons.person),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          children: [
                            mainTabWidget(context, 'My\nShops', 0),
                            mainTabWidget(context, 'My\nServices', 1),
                            mainTabWidget(context, '', 2),
                            mainTabWidget(context, '', 3),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: IndexedStack(
                    index: selectedMainTab,
                    children: [
                      Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey.shade100,
                                  ),
                                  child: Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0,
                                        ),
                                        child: Icon(Icons.search),
                                      ),
                                      Expanded(
                                        child: TextField(
                                          decoration: InputDecoration(
                                            hintText: 'Search...',

                                            // isDense: true,
                                            border: InputBorder.none,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                height: 45,
                                width: 100,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                    bottomLeft: Radius.circular(10),
                                  ),
                                  color: Colors.blueGrey.shade900,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "data",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),

                          Column(
                            children: [
                              /// SEARCH BAR
                              const SizedBox(height: 12),

                              /// CATEGORIES
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: const [
                                  _TabItem('All', Icons.apps),
                                  _TabItem('Christmas', Icons.celebration),
                                  _TabItem('Pharmacy', Icons.medical_services),
                                  _TabItem('Fresh', Icons.apple),
                                  _TabItem('Electronics', Icons.headphones),
                                ],
                              ),
                            ],
                          ),
                          CategoryShopSection(
                            categories: [
                              CategoryModel(
                                categoryId: "Kirana (General Store)",
                                name: "Kirana (General Store)",
                                image: "",
                              ),
                            ],
                            allShops: shops,
                          ),

                          for (final shop in shops) ...[
                            ShopCard(shop: shop),
                            RandomProductsRow(shopId: shop.shopId, shopPath: regionPath!),
                          ],
                        ],
                      ),
                      MyServicesPage()
                    ],
                  ),
                )

              ],
            ),
    );
  }

  Widget mainTabWidget(BuildContext, String label, int index) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: () {
        setState(() {
          selectedMainTab = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: index == selectedMainTab
              ? Colors.blueGrey.shade900
              : Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            color: index == selectedMainTab
                ? Colors.blueGrey.shade50
                : Colors.blueGrey.shade900,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}

class _TabItem extends StatelessWidget {
  final String label;
  final IconData icon;

  const _TabItem(this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.grey.shade200,
            child: Icon(icon, size: 20),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}
