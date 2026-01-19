import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:getmystreet/user%20view/new%20auth/uv%20profile_complete_page.dart';

import '../d main page.dart';
import '../models/delivery_person_model.dart';
import 'delivery_face_verification_page.dart';
import 'dv login page.dart';
import 'dv profile_complete_page.dart';
import 'dv_document_upload_page.dart';
import 'dv_verification_status_page.dart';


class DVRoleRedirectPage extends StatefulWidget {
  final Map<String, dynamic> prefillData;
  final String provider;

  const DVRoleRedirectPage({
    super.key,
    required this.provider,
    required this.prefillData,
  });

  @override
  State<DVRoleRedirectPage> createState() => _DVRoleRedirectPageState();
}

class _DVRoleRedirectPageState extends State<DVRoleRedirectPage> {
  @override
  void initState() {
    super.initState();
    _decideNavigation();
  }

  Future<void> _decideNavigation() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DVLoginPage()),
      );
      return;
    }

    await _fetchAndNavigate(user.uid);
  }

  Future<void> _fetchAndNavigate(String uid) async {
    final firestore = FirebaseFirestore.instance;
    print("object...........................................................................");

    try {
      final snap = await firestore
          .collection('delivery_partner_profiles')
          .doc(uid)
          .get();

      if (!mounted) return;

      /// 1️⃣ PROFILE NOT EXISTS → BASIC PROFILE
      if (!snap.exists) {
        final fbUser = FirebaseAuth.instance.currentUser;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DVProfileCompletePage(
              uid: uid,
              email: widget.prefillData["email"] ??
                  fbUser?.email ??
                  "",
              name: widget.prefillData["name"] ??
                  fbUser?.displayName ??
                  "",
              photoUrl: widget.prefillData["photoUrl"] ??
                  fbUser?.photoURL,
              fromGoogle: widget.provider == "google",
            ),
          ),
        );
        return;
      }

      final partner = DeliveryPartnerModel.fromJson(snap.data()!);

      /// 🚫 REJECTED
      if (partner.status == DeliveryPartnerStatus.rejected) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DVVerificationStatusPage(
              partnerId: partner.partnerId,
            ),
          ),
        );
        return;
      }

      /// ✅ FULLY VERIFIED
      if (partner.isFullyVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DMainPage()),
        );
        return;
      }

      /// 📄 DOCUMENT UPLOAD
      if (!partner.documentVerification.uploaded) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DVDocumentUploadPage(partner: partner),
          ),
        );
        return;
      }
      print("object");

      /// 📄 DOCUMENT REVIEW
      if (!partner.documentVerification.isVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DVVerificationStatusPage(
              partnerId: partner.partnerId,
            ),
          ),
        );
        return;
      }

      /// 🙂 FACE CAPTURE
      if (!partner.faceVerification.captured) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DeliveryFaceVerificationPage(
              partnerId: partner.partnerId,
            ),
          ),
        );
        return;
      }

      /// 🙂 FACE REVIEW
      if (!partner.faceVerification.isVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => DVVerificationStatusPage(
              partnerId: partner.partnerId,
            ),
          ),
        );
        return;
      }

      /// ⏳ FINAL REVIEW
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DVVerificationStatusPage(
            partnerId: partner.partnerId,
          ),
        ),
      );
    } catch (e) {
      debugPrint("Delivery redirect error: $e");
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
            Text("Checking your delivery profile..."),
          ],
        ),
      ),
    );
  }
}

