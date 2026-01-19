import 'dart:async';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/shop%20view/pages/so%20settings%20page/settings_page.dart';
import 'package:getmystreet/shop%20view/pages/shops/shop%20owner%20homepage.dart';
import 'package:getmystreet/shop%20view/services/owner_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';


import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'delivery_partner_home.dart';



class DMainPage extends StatefulWidget {
  const DMainPage({super.key});

  @override
  State<DMainPage> createState() => _DMainPageState();
}

class _DMainPageState extends State<DMainPage> {
  // final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";
  // final SOService _soService = SOService();
  // late DocumentReference shopDocRef ;
  int currentPageIndex = 0;
  // bool _loading = true;
  //
  // /// 🔥 REAL SHOP
  // ShopModel? _currentShop;
  //
  // @override
  // void initState() {
  //   super.initState();
  //   _initShop();
  // }
  //
  // // ---------------- INIT ----------------
  //
  // Future<void> _initShop() async {
  //   /// 1️⃣ Get default profile shop (FIELD)
  //   final profileShop =
  //   await _soService.getDefaultProfileShop(uid);
  //
  //   if (profileShop != null) {
  //     final shop =
  //     await _soService.getShopByRef(profileShop.shopRef);
  //
  //     setState(() {
  //       shopDocRef = profileShop.shopRef;
  //
  //       _currentShop = shop;
  //       _loading = false;
  //     });
  //     return;
  //   }
  //
  //   /// 2️⃣ No default → force picker
  //   await _showShopPicker();
  //   setState(() => _loading = false);
  // }
  //
  // // ---------------- SHOP PICKER ----------------
  //
  // Future<void> _showShopPicker() async {
  //   final profileShops =
  //   await _soService.getProfileShops(uid);
  //
  //   if (profileShops.isEmpty) return;
  //
  //   await showModalBottomSheet(
  //     context: context,
  //     isDismissible: false,
  //     enableDrag: false,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (_) {
  //       return SafeArea(
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             const SizedBox(height: 12),
  //             const Text(
  //               "Select Your Shop",
  //               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //             ),
  //             const SizedBox(height: 16),
  //             ...profileShops.map(_profileShopTile),
  //             const SizedBox(height: 20),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
  //
  // Widget _profileShopTile(O_ProfileShopModel shop) {
  //   return ListTile(
  //     leading: CircleAvatar(
  //       radius: 24,
  //       backgroundColor: Colors.grey.shade200,
  //       backgroundImage:
  //       shop.imageUrl.isNotEmpty ? NetworkImage(shop.imageUrl) : null,
  //       child: shop.imageUrl.isEmpty
  //           ? const Icon(Icons.store, color: Colors.grey)
  //           : null,
  //     ),
  //     title: Text(shop.name),
  //     trailing: const Icon(Icons.chevron_right),
  //     onTap: () async {
  //       final selectedProfileShop =
  //       await _soService.setDefaultProfileShop(
  //         ownerId: uid,
  //         shopId: shop.shopId,
  //       );
  //
  //       if (selectedProfileShop == null) return;
  //
  //       final realShop =
  //       await _soService.getShopByRef(selectedProfileShop.shopRef);
  //
  //       if (!mounted) return;
  //
  //       Navigator.pop(context);
  //
  //       setState(() {
  //         _currentShop = realShop;
  //       });
  //     },
  //   );
  // }
  //
  // // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    // if (_loading) {
    //   return const Scaffold(
    //     body: Center(child: CircularProgressIndicator()),
    //   );
    // }
    //
    // if (_currentShop == null) {
    //   return const Scaffold(
    //     body: Center(child: Text("No shop available")),
    //   );
    // }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          IndexedStack(
            index: currentPageIndex,
            children:  [
              DeliveryPartnerHome(partnerId: 'ZlYEGF5ngXdal0Y3Qcim47qjpJW2', currentLocation: LatLng(17.4551969, 78.3883182),)
            ],
          ),

          /// TOP BAR
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  color: Colors.white.withOpacity(0.85),
                  padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  child: SafeArea(
                    bottom: false,
                    child: Text(
                      "name",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// BOTTOM NAV
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: _bottomIcon(
                        index: 0,
                        text: 'orders',
                        icon: Icons.list_alt,
                      ),
                    ),
                    Expanded(
                      child: _bottomIcon(
                        index: 1,
                        text: 'shops',
                        icon: Icons.store,
                      ),
                    ),
                    Expanded(
                      child: _bottomIcon(
                        index: 2,
                        text: 'settings',
                        icon: Icons.settings,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomIcon({
    required int index,
    required String text,
    required IconData icon,
  }) {
    final bool isSelected = index == currentPageIndex;
    final Color iconColor =
    isSelected ? Colors.blueGrey.shade900 : Colors.blueGrey.shade300;

    return InkWell(
      onTap: () {
        setState(() {
          currentPageIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: isSelected ? 28 : 26),
          Text(
            text,
            style: TextStyle(
              color: iconColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}