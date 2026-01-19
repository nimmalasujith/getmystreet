import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/new%20auth/profile_complete_page.dart';

import '../shop view/so main page.dart';
import 'so login page.dart';


class ShopOwnerRoleRedirectPage extends StatefulWidget {
  final Map<String, dynamic> prefillData;
  final String provider;
  String mode;

   ShopOwnerRoleRedirectPage({
    super.key,
    required this.provider,
    required this.prefillData,
    required this.mode,
  });

  @override
  State<ShopOwnerRoleRedirectPage> createState() => _ShopOwnerRoleRedirectPageState();
}

class _ShopOwnerRoleRedirectPageState extends State<ShopOwnerRoleRedirectPage> {
  @override
  void initState() {
    super.initState();
    _decideNavigation();
  }

  Future<void> _decideNavigation() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => shopOwnerLoginPage()),
      );
      return;
    }

    await _fetchAndNavigate(uid);
  }

  Future<void> _fetchAndNavigate(String uid) async {
    final firestore = FirebaseFirestore.instance;

    try {
      final userDoc = await firestore.collection('shop_owner_profiles').doc(uid).get();

      if (!mounted) return;

      // 🔹 User exists → Go to student home
      if (userDoc.exists) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SOMainPage()),
        );
        return;
      }

      // 🔹 If user does NOT exist → collect data from Firebase + prefillData
      final fbUser = FirebaseAuth.instance.currentUser;

      final email = widget.prefillData["email"] ?? fbUser?.email ?? "";
      final name = widget.prefillData["name"] ?? fbUser?.displayName ?? "";
      final photoUrl = widget.prefillData["photoUrl"] ?? fbUser?.photoURL ?? "";

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SOProfileCompletePage(
            uid: uid,
            email: email,
            name: name,
            photoUrl: photoUrl,
            fromGoogle: widget.provider == "google",
          ),
        ),
      );
    } catch (e) {
      print("Error fetching user: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("Fetching your data..."),
          ],
        ),
      ),
    );
  }
}


