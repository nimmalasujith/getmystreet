import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:getmystreet/shop%20view/pages/so%20settings%20page/settings_page.dart';
import 'package:getmystreet/shop%20view/pages/shops/shop%20owner%20homepage.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'pages/uv_homepage/UserHomePage.dart';
import 'cart_page.dart';

class UVMainPage extends StatefulWidget {
  @override
  State<UVMainPage> createState() => _UVMainPageState();
}

class _UVMainPageState extends State<UVMainPage> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          IndexedStack(
            index: currentPageIndex,
            children: [UserHomePage(), CartPage(), SizedBox(), SizedBox()],
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: bottomIcon(
                            index: 0,
                            text: 'Home',
                            icon: LucideIcons.home,
                          ),
                        ),
                        Expanded(
                          child: bottomIcon(
                            index: 1,
                            text: 'category',
                            icon: LucideIcons.moreHorizontal,
                          ),
                        ),  Expanded(
                          child: bottomIcon(
                            index: 1,
                            text: 'orders',
                            icon: LucideIcons.listOrdered,
                          ),
                        ),
                        Expanded(
                          child: bottomIcon(
                            index: 2,
                            text: 'settings',
                            icon: LucideIcons.settings,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ Bottom Nav Normal Icon
  Widget bottomIcon({
    required int index,
    required String text,
    required IconData icon,
  }) {
    final bool isSelected = index == currentPageIndex;
    final Color iconColor = isSelected
        ? Colors.blueGrey.shade900
        : Colors.blueGrey.shade300;

    return InkWell(
      onTap: () {
        setState(() {
          currentPageIndex = index;
        });
      },
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: isSelected ? 28 : 26),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              color: iconColor,
              fontSize: 10,
              height: 0,
            ),
          ),
        ],
      ),
    );
  }
}
