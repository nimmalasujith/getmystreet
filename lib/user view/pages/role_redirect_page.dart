// lib/pages/role_redirect_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'uv_homepage/UserHomePage.dart';
import 'profile_complete_page.dart';

class RoleRedirectPage extends StatefulWidget {
  final Map<String, dynamic> prefillData;
  final String provider;
  const RoleRedirectPage({super.key, required this.provider, required this.prefillData});
  @override
  State<RoleRedirectPage> createState() => _RoleRedirectPageState();
}

class _RoleRedirectPageState extends State<RoleRedirectPage> {
  @override
  void initState() {
    super.initState();
    _decideNavigation();
  }

  Future<void> _decideNavigation() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Scaffold(body: Center(child: Text('Not logged in')))));
      return;
    }
    await _fetchAndNavigate(uid);
  }

  Future<void> _fetchAndNavigate(String uid) async {
    final firestore = FirebaseFirestore.instance;
    try {
      final userDoc = await firestore.collection('users').doc(uid).get();

      if (!mounted) return;

      if (userDoc.exists) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => UserHomePage()));
        return;
      }

      final fbUser = FirebaseAuth.instance.currentUser;
      final email = widget.prefillData["email"] ?? fbUser?.email ?? "";
      final name = widget.prefillData["name"] ?? fbUser?.displayName ?? "";
      final photoUrl = widget.prefillData["photoUrl"] ?? fbUser?.photoURL ?? "";

      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ProfileCompletePage(uid: uid, email: email, name: name, photoUrl: photoUrl, fromGoogle: widget.provider == "google")));
    } catch (e) {
      debugPrint("Error fetching user: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}