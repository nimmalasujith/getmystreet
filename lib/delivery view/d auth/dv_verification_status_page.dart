import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../d main page.dart';
import '../models/delivery_person_model.dart';


class DVVerificationStatusPage extends StatefulWidget {
  final String partnerId;

  const DVVerificationStatusPage({
    super.key,
    required this.partnerId,
  });

  @override
  State<DVVerificationStatusPage> createState() =>
      _DVVerificationStatusPageState();
}

class _DVVerificationStatusPageState extends State<DVVerificationStatusPage> {
  StreamSubscription<DocumentSnapshot>? _sub;

  @override
  void initState() {
    super.initState();
    _listenPartner();
  }

  void _listenPartner() {
    _sub = FirebaseFirestore.instance
        .collection("delivery_partner_profiles")
        .doc(widget.partnerId)
        .snapshots()
        .listen((doc) {
      if (!doc.exists || !mounted) return;

      final partner = DeliveryPartnerModel.fromJson(doc.data()!);

      /// ✅ Fully verified → go to main page
      if (partner.isFullyVerified) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DMainPage()),
        );
        return;
      }
      //
      // /// ➡️ Documents verified but face pending
      // if (partner.documentVerification.isVerified &&
      //     !partner.faceVerification.captured) {
      //   Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(
      //       builder: (_) => DVFaceCapturePage(partner: partner),
      //     ),
      //   );
      // }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Widget _statusTile({
    required String title,
    required bool completed,
    String? subtitle,
    bool rejected = false,
  }) {
    return ListTile(
      leading: Icon(
        rejected
            ? Icons.cancel
            : completed
            ? Icons.check_circle
            : Icons.hourglass_bottom,
        color: rejected
            ? Colors.red
            : completed
            ? Colors.green
            : Colors.orange,
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Verification Status"),
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("delivery_partner_profiles")
            .doc(widget.partnerId)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final partner =
          DeliveryPartnerModel.fromJson(snap.data!.data()!);

          final doc = partner.documentVerification;
          final face = partner.faceVerification;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Your profile is under verification",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "This usually takes 24–48 hours. You will be notified once approved.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                /// ✅ BASIC PROFILE
                _statusTile(
                  title: "Basic Profile",
                  completed: true,
                ),

                /// 📄 DOCUMENTS
                _statusTile(
                  title: "Document Verification",
                  completed: doc.isVerified,
                  rejected: doc.rejectionReason != null,
                  subtitle: doc.rejectionReason ??
                      (doc.uploaded
                          ? "Under review"
                          : "Documents not uploaded"),
                ),

                /// 🧍 FACE VERIFICATION
                _statusTile(
                  title: "Face Verification",
                  completed: face.isVerified,
                  rejected: face.rejectionReason != null,
                  subtitle: face.rejectionReason ??
                      (face.captured
                          ? "Under review"
                          : "Face capture pending"),
                ),

                const Spacer(),

                /// ⏳ STATUS MESSAGE
                if (partner.status ==
                    DeliveryPartnerStatus.pendingVerification)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Please wait while we verify your details.",
                          ),
                        ),
                      ],
                    ),
                  ),

                if (partner.status ==
                    DeliveryPartnerStatus.rejected)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.error, color: Colors.red),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Your profile was rejected. Please contact support.",
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}